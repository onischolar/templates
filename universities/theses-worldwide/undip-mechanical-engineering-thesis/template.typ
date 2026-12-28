#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"Tesis")=="Disertasi"
  let advisers=if named{g("advisor").split("\n").filter(has)}else{()}
  let examiners=if named{g("committee").split("\n").filter(has)}else{()}
  let size=if phd{11pt}else{12pt}
  let pitch=size*1.725
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  let phase=state("undip-phase",0)
  let chapter=state("undip-chapter","")
  let is-chapter=()=>query(heading.where(level:1)).any(h=>h.location().page()==here().page() and h.numbering!=none)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"id",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:if phd{(left:35mm,right:25mm,top:35mm,bottom:25mm)}else{(left:40mm,right:30mm,top:30mm,bottom:30mm)},numbering:"i",header:context {
    if not phd and phase.get()==2 and not is-chapter() and not query(metadata.where(value:"undip-appendix-divider")).any(m=>m.location().page()==here().page()){let start=query(metadata.where(value:"undip-body-start")).first(default:none)
      align(right,if start==none{counter(page).display("1")}else{str(here().page()-start.location().page()+1)})}
  },footer:context {
    let p=phase.get()
    if p==1 and counter(page).get().first()>1{align(center,counter(page).display("i"))}
    if p==2 and phd{align(right,counter(page).display("1"))}
    if p==2 and not phd and is-chapter(){align(center,counter(page).display("1"))}
  })
  set par(leading:lead,spacing:if phd{lead}else{size*1.15},first-line-indent:if phd{(amount:12mm,all:false)}else{0pt},justify:true)
  let single(c)={
    set par(leading:size*.15,spacing:size*.15,first-line-indent:0pt,justify:true)
    c
  }
  let centered(c,sz:size,bold:false)=block(width:100%,{
    set par(leading:sz*.15,spacing:sz*.15,justify:false,first-line-indent:0pt)
    align(center,text(size:sz,weight:if bold{"bold"}else{"regular"},c))
  })
  show heading:set text(size:if phd{12pt}else{12pt},weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,justify:false)
  show heading:set block(above:if phd{lead}else{3*13.8pt - 12pt},below:lead,sticky:true)
  show heading.where(level:1):set text(size:if phd{14pt}else{12pt})
  let front(c,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,c))
  let hidden(c)={show heading:_=>[];heading(level:1,numbering:none,outlined:true,c)}
  let logo={
    if has(s("cover-logo")){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(height:35mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(35mm)}
  }
  let cover={
    if phd {
      logo
      v(6mm)
      centered([DISERTASI],sz:14pt,bold:true)
      v(16mm)
      centered(upper(meta.title),sz:14pt,bold:true)
      v(16mm)
      centered([Oleh:])
      if named{centered([#names#linebreak()#g("student_id")])}
      v(15mm)
      centered([Diajukan sebagai Bahan Ujian #if g("defense_type",d:"open") == "open" { [Promosi (Terbuka)] } else { [Tertutup] }#linebreak()dan sebagai Salah Satu Syarat dalam Memperoleh Gelar Doktor Teknik Mesin#linebreak()Fakultas Teknik Universitas Diponegoro])
      v(1fr)
      centered([PROGRAM DOKTOR TEKNIK MESIN#linebreak()FAKULTAS TEKNIK UNIVERSITAS DIPONEGORO#linebreak()SEMARANG#if has(g("year")) { [#linebreak()#g("year")] }],sz:14pt,bold:true)
    }else {
      centered(upper(meta.title),sz:18pt,bold:true)
      v(18mm)
      logo
      v(14mm)
      centered([TESIS],sz:16pt,bold:true)
      v(10mm)
      centered([Diajukan sebagai salah satu syarat#linebreak()untuk memperoleh gelar#linebreak()Magister Teknik Mesin pada Program Pascasarjana#linebreak()Universitas Diponegoro],bold:true)
      v(12mm)
      centered([Disusun oleh:],bold:true)
      if named{centered([#upper(names)#linebreak()NIM. #g("student_id")],sz:14pt,bold:true)}
      v(1fr)
      centered([PROGRAM STUDI MAGISTER TEKNIK MESIN#linebreak()PROGRAM PASCASARJANA#linebreak()UNIVERSITAS DIPONEGORO SEMARANG#linebreak()#g("year")],sz:16pt,bold:true)
    }
  }
  cover
  next()
  phase.update(1)
  counter(page).update(1)
  if phd {
    hidden([HALAMAN JUDUL])
    cover
    next()
  }else{
    // The source master's cover is counted as page i but the first printed leaf is ii.
    counter(page).update(2)
  }
  if named {
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:true)
    if phd{
      front([HALAMAN PENGESAHAN])
      logo
      centered([DISERTASI],sz:14pt,bold:true)
      v(5mm)
      centered(upper(meta.title),sz:14pt,bold:true)
      v(5mm)
      centered([Oleh:#linebreak()#names#linebreak()#g("student_id")])
      v(8mm)
      centered([Diajukan sebagai Bahan Ujian #if g("defense_type",d:"open") == "open" { [Promosi (Terbuka)] } else { [Tertutup] }#linebreak()dan sebagai Salah Satu Syarat dalam Memperoleh Gelar Doktor Teknik Mesin#linebreak()Fakultas Teknik Universitas Diponegoro])
      v(5mm)
      align(right,[Semarang, #g("approval_date")#linebreak()Mahasiswa,#v(10mm)#names#linebreak()NIM. #g("student_id")])
      centered([Menyetujui,])
      grid(columns:(1fr,1fr),align:center+top,column-gutter:8mm,..range(calc.max(2,advisers.len())).map(i=>block(width:100%,{
        if i==0{[Promotor]}else{[Ko-Promotor]}
        v(10mm)
        advisers.at(i,default:"")
      })))
      v(5mm)
      centered([Mengetahui,#linebreak()Ketua Program Doktor Teknik Mesin FT UNDIP#linebreak()#g("program_head")])
    }else {
      hidden([HALAMAN PENGESAHAN])
      centered(upper(meta.title),bold:true)
      v(10mm)
      centered([Disusun oleh:#linebreak()#names#linebreak()NIM. #g("student_id")],bold:true)
      v(8mm)
      [Telah dipertahankan di depan Tim Penguji dalam Ujian Tesis pada tanggal #g("approval_date") dan dinyatakan telah memenuhi syarat untuk memperoleh gelar Magister Teknik pada Program Studi Magister Teknik Mesin, Fakultas Teknik, Program Pascasarjana Universitas Diponegoro.]
      v(8mm)
      let people=advisers+examiners
      grid(columns:(1fr,35mm),align:left+top,row-gutter:5mm,column-gutter:10mm,..people.enumerate().map(((i,a))=>([#(i+1). #a#linebreak()#if i == 0 { [Pembimbing] } else if i < advisers.len() { [Co-Pembimbing] } else { [Penguji] }],line(length:90%,stroke:.5pt))).flatten())
      v(8mm)
      align(right,block(width:65mm,[Semarang, #g("approval_date")#linebreak()Mengetahui,#linebreak()Ketua Program Studi#v(12mm)#g("program_head")#linebreak()NIP. #g("head_id")]))
    }
    if has(s("approval")){s("approval")}
    next()
    if not phd and has(s("originality")) {block(width:100%,above:6pt,below:6pt,[Surat pernyataan keaslian pada bagian ini dicetak untuk disertasi. Pilih Disertasi.])}
    if phd {
      front([SURAT PERNYATAAN KEASLIAN])
      if has(s("originality")){s("originality")}else{[Saya menyatakan bahwa disertasi ini adalah karya saya sendiri. Semua sumber dan kontribusi orang lain telah saya nyatakan sesuai dengan kaidah ilmiah.];v(18mm);align(right,[Semarang, #g("approval_date")#v(15mm)#names#linebreak()NIM. #g("student_id")])}
      next()
      if has(s("acknowledgements")){front([UCAPAN TERIMA KASIH]);s("acknowledgements");next()}
      if has(s("preface")){front([KATA PENGANTAR]);s("preface");next()}
    }
  }
  let ab(en:false)={
    front(if en{[ABSTRACT]}else{[ABSTRAK]})
    if not phd{
      v(8mm)
      centered(if en{g("title_en",d:meta.title)}else{meta.title},bold:true)
      if named{v(8mm);centered([Disusun oleh:#linebreak()#upper(names)#linebreak()NIM. #g("student_id")],bold:true)}
      v(8mm)
    }
    single({
      s(if en{"abstract-en"}else{"abstract"})
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #k.join(", ")]}
    })
    next()
  }
  if has(s("abstract")){ab()}
  if has(s("abstract-en")){ab(en:true)}
  if not phd and named{
    front([PEDOMAN PENGGUNAAN TESIS])
    if has(s("usage")){s("usage")}else{[Tesis tidak diterbitkan sebagai publikasi tersendiri. Penggunaan dan pengutipan dilakukan sesuai dengan kaidah ilmiah serta ketentuan hak cipta yang berlaku.]}
    next()
    if has(s("dedication")){hidden([HALAMAN PERUNTUKAN]);v(1fr);centered(s("dedication"),sz:16pt,bold:true);v(1fr);next()}
    if has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
    if has(s("preface")){front([PRAKATA]);s("preface");next()}
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front([DAFTAR ISI],outlined:false)
    single({
      show outline.entry.where(level:1): it=>{
        let h=it.element
        if h.numbering!=none and h.supplement==[Bab]{
          let n=counter(heading).at(h.location()).first()
          link(h.location(),it.indented([BAB #n],[#upper(it.body()) #box(width:1fr,repeat[.]) #it.page()]))
        }else{it}
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(c,t)=context if query(t).len()>0{front(c);single(outline(title:none,target:t));next()}
  let list-app()=context if query(heading.where(supplement:[Lampiran])).len()>0{front([DAFTAR LAMPIRAN]);single(outline(title:none,target:heading.where(supplement:[Lampiran]),depth:1));next()}
  if not phd{list-app()}
  if phd{listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))}
  listof(if phd{[DAFTAR GAMBAR]}else{[DAFTAR GAMBAR DAN ILUSTRASI]},figure.where(kind:image,outlined:true))
  if not phd{listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))}
  if has(s("abbreviations")) or has(s("symbols")){front([DAFTAR SINGKATAN DAN LAMBANG]);single(s("abbreviations"));single(s("symbols"));next()}
  if phd{list-app()}
  phase.update(2)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("undip-body-start")
  counter(heading).update(0)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let fnum(n)=if chapter.get()==""{str(n)}else{[#chapter.get().#n]}
  set figure(numbering:fnum,gap:lead)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:size,weight:if phd{"bold"}else{"regular"})
  show figure.caption:set par(first-line-indent:0pt,leading:size*.15,spacing:size*.15,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if c.position==top and not phd{left}else{center},c))
  show table.cell:set par(first-line-indent:0pt,leading:size*.15,spacing:size*.15,justify:false)
  show table.cell:set text(size:if phd{10pt}else{12pt},hyphenate:true)
  show table.cell: it=>block(width:100%,inset:2pt,it.body)
  set table(align:left+top,stroke:.5pt)
  show figure.where(kind:table): f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header{f}
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=if phd{150mm}else{140mm}
      let tw=if equal{available}else{measure(t,width:available).width}
      set table(stroke:(x,y)=>(left:.5pt,right:.5pt,top:none,bottom:.5pt))
      show table.cell: c=>context {
        let head=c.y==0
        let continued=phd and head and here().page()>f.location().page()
        let cap=if continued{
          let prefix=chapter.at(f.location())
          let num=f.caption.counter.at(f.location()).first()
          block(width:tw+2pt,above:0pt,below:0pt,fill:white,inset:(left:1pt,right:1pt,bottom:8pt),align(center,single(strong([Tabel #prefix.#num. #f.caption.body (lanjutan)]))))
        }else{[]}
        let gap=if continued{measure(cap,width:tw).height}else{0pt}
        block(width:if equal{tw*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,dx:-1pt,cap)}
            place(top+left,dy:gap,line(length:tw,stroke:.5pt))
          }
          if continued{v(gap,weak:false)}
          block(width:100%,inset:2pt,c.body)
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan],number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{[#if phd { [BAB] } else { [Bab] } #ns.first()#linebreak()]}else{numbering("1.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:if phd{lead}else{3*13.8pt-12pt})
    show heading.where(level:1):h=>{
      next()
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset-floats()
      if phd{upper(h)}else{h}
    }
    s("body")
  }
  if has(s("bibliography")){next();front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:size,leading:size*.15,hanging-indent:1cm)}
  if named and has(s("publications")){next();front([DAFTAR PUBLIKASI ILMIAH]);single(s("publications"))}
  if has(s("appendix")){
    next()
    if not phd {
      metadata("undip-appendix-divider")
      v(1fr)
      centered([LAMPIRAN],sz:18pt,bold:true)
      v(1fr)
      next()
    }
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{[Lampiran #numbering("A",ns.first())]}else{numbering("A.1.1",..ns)}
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
