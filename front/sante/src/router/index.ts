import { createRouter, createWebHistory } from '@ionic/vue-router';
import type { RouteRecordRaw } from 'vue-router';

const routes: RouteRecordRaw[] = [
  { path: '/', redirect: '/patients' },
  { path: '/patients', component: () => import('@/views/PatientsPage.vue') },
  { path: '/patients/:id', component: () => import('@/views/FichePatientPage.vue') },
  {
    path: '/patients/:id/consultations/:idConsultation',
    component: () => import('@/views/ConsultationPage.vue'),
  },
];

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});

export default router;
