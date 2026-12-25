#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")}else{""}
  let kind = g("degree_type",d:"Skripsi")
  let ug = kind=="Skripsi"
  let phd = kind=="Disertasi"
  let multi = phd or kind=="Tesis Multitopik"
  let degree = if ug{"Skripsi"}else if phd{"Disertasi"}else{"Tesis"}
  let level = if ug{"sarjana"}else if phd{"doktor"}else{"magister"}
  let faculty = g("faculty")
  let program = g("program")
  let department = g("department")
  let advisors = if named{g("advisor").split("\n").filter(has)}else{()}
  let ids = if named{g("advisor_id").split("\n").filter(has)}else{()}
  let chapter = state("unhas-chapter","")
  let in-appendix = state("unhas-app",false)
  let next() = pagebreak(weak:true)
  let marker(n) = query(metadata.where(value:n)).first(default:none)
  let front-page() = {
    let a=marker("unhas-front")
    let b=marker("unhas-body")
    a!=none and here().page() >= a.location().page() and (b==none or here().page() < b.location().page())
  }
  let body-page() = {
    let b=marker("unhas-body")
    b!=none and here().page() >= b.location().page()
  }
  let chapter-page() = query(heading.where(level:1)).any(h=>h.location().page()==here().page() and h.numbering!=none)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(width:176mm,height:250mm,margin:22.5mm,numbering:"i",footer:none,header:context{
    if front-page(){align(right,numbering("i",here().page()-marker("unhas-front").location().page()+4))}
    if body-page() and not chapter-page(){
      let b=marker("unhas-body")
      align(right,str(here().page()-b.location().page()+1))
    }
  })
  set par(leading:11.5pt * 1.15 - 10pt,spacing:11.5pt * 1.15 - 10pt,justify:true,first-line-indent:7.5mm)
  let single(c) = {
    set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
    c
  }
  let centerline(c,size:10pt,bold:false,fill:black) = block(width:100%,{
    set par(leading:size*.15,spacing:size*.15,first-line-indent:0pt,justify:false)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},fill:fill,c))
  })
  let library-line(fill:black) = centerline([PROGRAM STUDI #upper(program)#linebreak()#upper(faculty)#linebreak()UNIVERSITAS HASANUDDIN#linebreak()MAKASSAR#linebreak()#g("year")],size:11pt,bold:true,fill:fill)
  let graphic(k,h) = {
    if has(s(k)){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(height:h,fit:"contain")
      align(center,s(k))
    }
  }
  {
    let bg = if ug{rgb("#c00000")}else if phd{white}else{rgb("#00afe9")}
    let ink = if ug or phd{black}else{rgb("#f3d36a")}
    set page(fill:bg)
    single({
      centerline(meta.title,size:11pt,bold:true,fill:ink)
      if not ug and has(g("title_en")){v(5mm);centerline(g("title_en"),size:11pt,bold:true,fill:ink)}
      v(1fr)
      graphic("cover-illustration",85mm)
      v(1fr)
      if named{centerline([#upper(names)#linebreak()#g("student_id")],bold:true,fill:ink)}
      v(10mm)
      grid(columns:(25mm,1fr,25mm),align:center+horizon,column-gutter:2mm,
        graphic("cover-logo",32mm),library-line(fill:ink),[])
    })
  }
  next()
  counter(page).update(1)
  let hidden(c) = {
    show heading:_=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  hidden([HALAMAN JUDUL])
  single({
    centerline(meta.title,size:11pt,bold:true)
    v(1fr)
    if named{centerline([#upper(names)#linebreak()#g("student_id")],bold:true)}
    v(10mm)
    graphic("cover-logo",32mm)
    v(1fr)
    library-line()
  })
  next()
  hidden([PERNYATAAN PENGAJUAN])
  single({
    centerline(meta.title,size:11pt,bold:true)
    v(1fr)
    if ug and named{centerline([#names#linebreak()#g("student_id")]);v(8mm)}
    centerline([#degree#linebreak()sebagai salah satu syarat untuk mencapai gelar #level])
    v(7mm)
    centerline([Program Studi #program])
    v(6mm)
    if not ug and named{
      centerline([Disusun dan diajukan oleh])
      v(9mm)
      centerline([#names#linebreak()#g("student_id")])
      v(9mm)
    }
    centerline(if ug{[pada]}else{[kepada]})
    v(1fr)
    if ug and has(department){centerline([DEPARTEMEN #upper(department)],bold:true)}
    library-line()
  })
  next()
  let sig(label,name,id) = block(width:100%,{
    align(left,label)
    v(14mm)
    underline(name)
    parbreak()
    [NIP #id]
  })
  if named{
    hidden([HALAMAN PENGESAHAN])
    if has(s("approval-watermark")) {
      place(center+horizon,graphic("approval-watermark",90mm))
    }
    single({
      centerline(upper(degree),size:11pt,bold:true)
      v(4mm)
      centerline(meta.title,bold:true)
      v(5mm)
      centerline([#underline(upper(names))#linebreak()#g("student_id")],bold:true)
      v(8mm)
      centerline([telah dipertahankan di hadapan Panitia Ujian #level pada tanggal #g("approval_date")#linebreak()dan dinyatakan telah memenuhi syarat kelulusan])
      v(4mm)
      centerline([pada#linebreak()Program Studi #program#linebreak()#department#linebreak()#faculty#linebreak()Universitas Hasanuddin#linebreak()Makassar])
      v(5mm)
      if ug{
        grid(columns:(1fr,1fr),column-gutter:7mm,align:left+top,
          sig([Mengesahkan:#linebreak()Pembimbing tugas akhir,],advisors.at(0,default:""),ids.at(0,default:"")),
          sig([Mengetahui:#linebreak()Ketua Program Studi,],g("program_head"),g("head_id")))
      }else{
        if phd{
          align(center,block(width:60%,sig([Mengesahkan:#linebreak()Promotor,],advisors.at(0,default:""),ids.at(0,default:""))))
          grid(columns:(1fr,1fr),column-gutter:7mm,row-gutter:5mm,align:left+top,
            sig([Ko-promotor,],advisors.at(1,default:""),ids.at(1,default:"")),
            sig([Ko-promotor,],advisors.at(2,default:""),ids.at(2,default:"")))
        }else{
          centerline([Mengesahkan:])
          grid(columns:(1fr,1fr),column-gutter:7mm,align:left+top,
            sig([Pembimbing Utama],advisors.at(0,default:""),ids.at(0,default:"")),
            sig([Pembimbing Pendamping],advisors.at(1,default:""),ids.at(1,default:"")))
        }
        v(5mm)
        grid(columns:(1fr,1fr),column-gutter:7mm,align:left+top,
          sig([Ketua Program Studi,],g("program_head"),g("head_id")),
          sig([Dekan Fakultas/Sekolah,],g("dean"),g("dean_id")))
      }
      if has(s("approval")){s("approval")}
    })
    next()
  }else{counter(page).update(4)}
  metadata("unhas-front")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show heading:set block(above:13pt,below:7.25pt,sticky:true)
  let front(c,outlined:true)={
    show heading:set text(size:11pt)
    show heading:set align(center)
    show heading:set block(above:0pt,below:12pt,sticky:true)
    heading(level:1,numbering:none,outlined:outlined,c)
  }
  if named{
    front([PERNYATAAN KEASLIAN #upper(degree)#linebreak()DAN PELIMPAHAN HAK CIPTA])
    if has(s("originality")){s("originality")}
    v(5mm)
    align(right,block(width:65%,{
      [Makassar, #g("approval_date")#linebreak()Meterai dan tandatangan]
      v(15mm)
      [#names#linebreak()NIM #g("student_id")]
    }))
    next()
    if has(s("acknowledgements")){
      front([Ucapan Terima Kasih])
      s("acknowledgements")
      v(5mm)
      align(right,[Penulis,#linebreak()#names])
      next()
    }
  }
  let abstract-page(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    if has(content){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      {
        set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
        if named{
          let mentor-value = g("advisor_short")
          let mentors = if has(mentor-value){mentor-value.split("\n").filter(has).join("; ")}else{advisors.join("; ")}
          [#upper(names). #strong(if en and has(g("title_en")){g("title_en")}else{meta.title}).#if has(mentors){[ (#if en{[supervised by]}else{[dibimbing oleh]} #mentors).]}]
          parbreak()
        }
        content
        parbreak()
        let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#if en{[Keywords:]}else{[Kata kunci:]} #keys.join("; ")]}
      }
      next()
    }
  }
  abstract-page()
  abstract-page(en:true)
  if has(s("graphical-abstract")){front([ABSTRAK GRAFIS]);show figure:set figure(outlined:false,numbering:none);show figure:f=>f.body;s("graphical-abstract");next()}
  context if query(heading.where(outlined:true)).len()>3{
    front([DAFTAR ISI],outlined:true)
    align(right,strong([Halaman]))
    single({
      show outline.entry.where(level:1):it=>{
        let h=it.element
        let prefix=if h.numbering==none{[]}else if h.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(h.location()).first()). ]}else{[#it.prefix() ]}
        link(h.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#upper(prefix+it.body()) #box(width:1fr,repeat[.])],it.page()))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(c,t)=context if query(t).len()>0{
    front(c)
    grid(columns:(1fr,auto),align:(left,right),[Nomor urut],[Halaman])
    single(outline(title:none,target:t))
    next()
  }
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  context if query(heading.where(supplement:[Lampiran])).len()>0{
    front([DAFTAR LAMPIRAN])
    single(outline(title:none,target:heading.where(supplement:[Lampiran]),depth:1))
    next()
  }
  if has(s("symbols")){front([DAFTAR SINGKATAN, ISTILAH, DAN LAMBANG]);single(s("symbols"));next()}
  set page(numbering:"1")
  counter(page).update(1)
  metadata("unhas-body")
  counter(heading).update(0)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  reset-floats()
  let fnum(n)=if (multi or in-appendix.get()) and chapter.get()!=""{[#chapter.get().#n]}else{str(n)}
  set figure(numbering:n=>fnum(n),gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure:set align(center)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set table(align:left+top)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  // Official §5.4.1 continued caption; the same table remains native and repeatable.
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption!=none and hd!=none and hd.func()==table.header{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=131mm
      let tw=if equal{available}else{measure(t,width:available).width}
      if measure(t,width:available).height > 190mm {next()}
      // Let engine handle usual three-line defaults outside this official extended header.
      set table(stroke:(x,y)=>(top:none,bottom:if y==0{.5pt}else{none}))
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let num=f.caption.counter.at(f.location()).first()
          let prefix=chapter.at(f.location())
          let full=if (multi or in-appendix.at(f.location())) and prefix!=""{[#prefix.#num]}else{str(num)}
          block(width:tw,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(left,single([Lanjutan Tabel #full])))
        }else{[]}
        let gap=if continued{measure(cap,width:tw).height}else{0pt}
        block(width:if equal{tw*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,cap)}
            place(top+left,dy:gap,line(length:tw,stroke:.5pt))
          }
          if continued{v(gap,weak:false)}
          block(width:100%,inset:2pt,c.body)
        })
      }
      f
    }else{f}
  }
  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan],number-align:right)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1.35pt,spacing:1.35pt)
  show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt)
  {
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering("1.1.1.1",..n)}
    },supplement:[Bab])
    show heading.where(level:1):set text(size:11pt)
    show heading.where(level:1):set par(leading:11pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:12pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      chapter.update(str(counter(heading).at(h.location()).first()))
      if multi{reset-floats()}
      upper(h)
    }
    show heading.where(level:3):set block(below:13pt)
    s("body")
  }
  if has(s("bibliography")){
    next()
    front([DAFTAR PUSTAKA])
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,hanging-indent:7.5mm)
  }
  if has(s("appendix")){
    next()
    in-appendix.update(true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[Lampiran #numbering("1",n.first()).]}else{numbering("1.1.1",..n)}
    },supplement:[Lampiran])
    show heading.where(level:1):h=>{
      next()
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      reset-floats()
      h
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if ns.any(top){
      let i=ns.position(top)
      let prefix=ns.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      ns.at(i)
      prefix.join()
      ns.slice(i+1).join()
    }else{heading(level:1)[Data tambahan];a}
  }
}
