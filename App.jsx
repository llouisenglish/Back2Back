import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { useEffect, useState } from 'react'
import { supabase } from './lib/supabase'
import Layout from './components/Layout'
import Discover from './pages/Discover'
import DJProfile from './pages/DJProfile'
import MixFeed from './pages/MixFeed'
import Bookings from './pages/Bookings'
import Messages from './pages/Messages'
import MyProfile from './pages/MyProfile'
import Auth from './pages/Auth'
import Onboarding from './pages/Onboarding'

export default function App() {
  const [session, setSession] = useState(null)
  const [profile, setProfile] = useState(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session)
      if (session) fetchProfile(session.user.id)
      else setLoading(false)
    })
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setSession(session)
      if (session) fetchProfile(session.user.id)
      else { setProfile(null); setLoading(false) }
    })
    return () => subscription.unsubscribe()
  }, [])

  async function fetchProfile(userId) {
    const { data } = await supabase.from('profiles').select('*').eq('id', userId).single()
    setProfile(data)
    setLoading(false)
  }

  if (loading) return (
    <div style={{display:'flex',alignItems:'center',justifyContent:'center',height:'100vh',background:'#000',color:'#fff',fontFamily:'sans-serif',fontSize:14,letterSpacing:2}}>
      BACKTOBACK
    </div>
  )

  return (
    <BrowserRouter>
      <Routes>
        <Route path="/auth" element={!session ? <Auth /> : <Navigate to="/" />} />
        <Route path="/onboarding" element={session && !profile ? <Onboarding onComplete={p => setProfile(p)} /> : <Navigate to="/" />} />
        <Route path="/" element={<Layout session={session} profile={profile} />}>
          <Route index element={<Discover session={session} profile={profile} />} />
          <Route path="feed" element={<MixFeed session={session} profile={profile} />} />
          <Route path="bookings" element={<Bookings session={session} profile={profile} />} />
          <Route path="messages" element={session ? <Messages session={session} profile={profile} /> : <Navigate to="/auth" />} />
          <Route path="profile" element={session ? <MyProfile session={session} profile={profile} onUpdate={setProfile} /> : <Navigate to="/auth" />} />
          <Route path="dj/:username" element={<DJProfile session={session} profile={profile} />} />
        </Route>
      </Routes>
    </BrowserRouter>
  )
}
