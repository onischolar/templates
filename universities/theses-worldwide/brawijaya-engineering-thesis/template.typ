#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let kind=g("degree_type",d:"Skripsi")
  let ug=kind=="Skripsi"
  let phd=kind=="Disertasi"
  let level=if ug{"Sarjana"}else if phd{"Doktor"}else{"Magister"}
  let degree=g("degree_name",d:level+" Teknik")
  let program=g("program")
  let dept=g("department")
  let advisors=if named{g("advisor").split("\n").filter(has)}else{()}
  let ids=if named{g("advisor_id").split("\n").filter(has)}else{()}
  let panel=if named{g("committee").split("\n").filter(has)}else{()}
  let phase=state("ub-phase",0)
  let chapter=state("ub-chapter","")
  let next()=pagebreak(weak:true)
  let is-chapter=()=>query(heading.where(level:1)).any(h=>h.numbering!=none and h.supplement==[Bab] and h.location().page()==here().page())
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"id",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:(inside:30mm,outside:25mm,top:25mm,bottom:25mm),numbering:"i",header:context{
    if phase.get()==2 and not is-chapter(){
      let start=query(metadata.where(value:"ub-body-start")).first(default:none)
      let n=if start==none{counter(page).get().first()}else{here().page()-start.location().page()+1}
      align(if calc.odd(here().page()){right}else{left},str(n))
    }
  },footer:context{
    if phase.get()==1{align(center,counter(page).display("i"))}
    if phase.get()==2 and is-chapter(){align(center,counter(page).display("1"))}
  })
  set par(first-line-indent:(amount:7.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let single(c)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    c
  }
  let centered(c,sz:12pt,bold:false)=block(width:100%,{
    set par(first-line-indent:0pt,leading:sz*.15,spacing:sz*.15,justify:false)
    align(center,text(size:sz,weight:if bold{"bold"}else{"regular"},c))
  })
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let front(c,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,c))
  let hidden(c)={show heading:_=>[];heading(level:1,numbering:none,outlined:true,c)}
  let logo={
    if has(s("cover-logo")){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(height:50mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(50mm)}
  }
  let cover()={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    v(15mm)
    centered(upper(meta.title),sz:14pt,bold:true)
    v(10mm)
    centered(upper(kind),sz:16pt,bold:true)
    centered(if ug{upper(program)}else{[PROGRAM #upper(level) #upper(program)]},sz:14pt,bold:true)
    if has(g("specialization")){centered([MINAT #upper(g("specialization"))],sz:14pt)}
    v(5mm)
    centered([Ditujukan untuk memenuhi persyaratan#linebreak()memperoleh gelar #degree],bold:true)
    v(8mm)
    logo
    v(10mm)
    if named{centered([#upper(names)#linebreak()NIM. #g("student_id")],bold:true)}
    v(1fr)
    centered([UNIVERSITAS BRAWIJAYA#linebreak()FAKULTAS TEKNIK#linebreak()MALANG#linebreak()#g("year")],sz:14pt,bold:true)
  }
  cover()
  next()
  cover()
  next()
  let signature-grid(n)=grid(columns:(1fr,1fr),align:center+top,column-gutter:7mm,row-gutter:6mm,..range(n).map(i=>block(width:100%,{
    centered(if ug{[Dosen Pembimbing #numbering("I",i+1)]}else if phd{if i==0{[Pembimbing Utama]}else{[Pembimbing Pendamping #i]}}else{[Pembimbing #numbering("I",i+1)]})
    v(12mm)
    centered(advisors.at(i,default:""))
    centered([NIP. #ids.at(i,default:"")])
  })))
  let info(rows)=grid(columns:(45mm,auto,1fr),align:left+top,row-gutter:5pt,column-gutter:5pt,..rows.map(((a,b))=>(a,[:],b)).flatten())
  if named{
    single({
      if ug{
        front([LEMBAR PENGESAHAN],outlined:false)
        centered(upper(meta.title),bold:true)
        v(6mm)
        centered([SKRIPSI],sz:14pt,bold:true)
        centered([#upper(program) #upper(g("specialization"))])
        v(6mm)
        centered([Ditujukan untuk memenuhi persyaratan memperoleh#linebreak()gelar #degree])
        logo
      }else{
        centered(upper(kind),sz:14pt,bold:true)
        v(5mm)
        centered(upper(meta.title),bold:true)
      }
      v(5mm)
      centered([#upper(names)#linebreak()NIM. #g("student_id")],bold:true)
      v(5mm)
      centered(if ug{[#kind ini telah direvisi dan disetujui oleh dosen pembimbing pada#linebreak()tanggal #g("approval_date")]}else{[telah dipertahankan di depan komisi penguji pada tanggal #g("approval_date") dan dinyatakan telah memenuhi syarat untuk memperoleh gelar #degree]})
      v(5mm)
      if not ug{centered([Komisi Pembimbing,],bold:true)}
      signature-grid(if phd{calc.max(3,advisors.len())}else{calc.max(2,advisors.len())})
      v(5mm)
      centered([Mengetahui,#linebreak()#if ug{[Ketua Jurusan/Ketua Program Studi]}else{[Ketua Program #level #program]}])
      v(10mm)
      centered(g("program_head"))
      centered([NIP. #g("head_id")])
      if has(s("approval")){s("approval")}
    })
    next()
    if panel.len()>0 or has(g("examiner_decree")){
      front([IDENTITAS TIM PENGUJI],outlined:false)
      single({
        info((([JUDUL #upper(kind)],meta.title),([Nama Mahasiswa],names),([NIM],g("student_id")),([Program Studi],program),([Minat],g("specialization"))))
        v(8mm)
        strong([KOMISI PEMBIMBING:])
        parbreak()
        for (i,a) in advisors.enumerate(){info((([Pembimbing #(i+1)],a),));parbreak()}
        v(8mm)
        strong([TIM DOSEN PENGUJI:])
        parbreak()
        for (i,a) in panel.enumerate(){info((([Dosen Penguji #(i+1)],a),));parbreak()}
        info((([Tanggal Ujian],g("approval_date")),([SK Penguji],g("examiner_decree"))))
      })
      next()
    }
    front([PERNYATAAN ORISINALITAS #upper(kind)],outlined:false)
    if has(s("originality")){s("originality")}else{[Saya menyatakan bahwa naskah ini merupakan hasil karya saya sendiri. Semua sumber dan kontribusi pihak lain telah diakui sesuai dengan kaidah penulisan ilmiah dan ketentuan akademik yang berlaku.]}
    v(10mm)
    [Malang, #g("approval_date")#v(12mm)Mahasiswa,#v(18mm)#names#linebreak()NIM. #g("student_id")]
    next()
    if ug and has(s("plagiarism-certificate")){front([SERTIFIKAT BEBAS PLAGIASI],outlined:false);s("plagiarism-certificate");next()}
    if has(s("dedication")){v(1fr);align(right,emph(s("dedication")));v(1fr);next()}
    if ug and has(s("biography")){
      block(width:100%,above:6pt,below:6pt,[Riwayat hidup dimuat dalam format tesis atau disertasi. Pilih jenis naskah yang sesuai.])
    }
    if not ug{
      if has(s("biography")){front([RIWAYAT HIDUP],outlined:false);s("biography");next()}
      if has(s("acknowledgements")){front([UCAPAN TERIMA KASIH],outlined:false);s("acknowledgements");next()}
    }
  }
  let summary(en:false)={
    front(if en{[SUMMARY]}else{[RINGKASAN]},outlined:false)
    single({
      set par(first-line-indent:(amount:7.5mm,all:true))
      set text(style:if en{"italic"}else{"normal"})
      if named{
        set par(first-line-indent:0pt)
        let info=(if has(names){strong(upper(names))}else{none},if en{g("program_en",d:dept)}else{dept},if en{[Faculty of Engineering, Universitas Brawijaya]}else{[Fakultas Teknik Universitas Brawijaya]},g("date")).filter(has)
        let advisor-info=g("advisor_short",d:advisors.join("; "))
        [#info.join([, ]). #emph(if en{g("title_en",d:meta.title)}else{meta.title}).#if has(advisor-info){[ #if en{[Academic supervisor:]}else{[Dosen Pembimbing:]} #advisor-info.]}]
      }
      parbreak()
      s(if en{"abstract-en"}else{"abstract"})
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata kunci:]} #k.join(", ")]}
    })
    next()
  }
  if has(s("abstract")){summary()}
  if has(s("abstract-en")){summary(en:true)}
  phase.update(1)
  set page(numbering:"i")
  counter(page).update(1)
  if named and (has(s("preface")) or (ug and has(s("acknowledgements")))){
    front([PENGANTAR])
    if has(s("preface")){s("preface")}
    if ug and has(s("acknowledgements")){s("acknowledgements")}
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([DAFTAR ISI],outlined:false)
    single({
      show outline.entry.where(level:1): it=>{
        let h=it.element
        let prefix=if h.numbering==none{[]}else if h.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(h.location()).first()) ]}else{[#it.prefix() ]}
        link(h.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#strong(upper(prefix+it.body())) #box(width:1fr,repeat[.])],it.page()))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(c,t)=context if query(t).len()>0{front(c);single(outline(title:none,target:t));next()}
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  context if query(heading.where(supplement:[Lampiran])).len()>0{front([DAFTAR LAMPIRAN]);single(outline(title:none,target:heading.where(supplement:[Lampiran]),depth:1));next()}
  if has(s("symbols")){front([DAFTAR SIMBOL]);single(s("symbols"));next()}
  if has(s("abbreviations")){front([DAFTAR SINGKATAN]);single(s("abbreviations"));next()}
  phase.update(2)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("ub-body-start")
  counter(heading).update(0)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let fnum(n,sep:".")=if chapter.get()==""{str(n)}else{[#chapter.get()#sep#n]}
  set figure(numbering:n=>fnum(n),gap:8.7pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[  ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,if c.position==top{emph(c)}else{c}))
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set align(left)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show table.cell:set text(hyphenate:true)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  set table(align:left+top)
  set math.equation(numbering:n=>[(#fnum(n,sep:"-"))],supplement:[Persamaan],number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{[BAB #numbering("I",ns.first())#linebreak()]}else{numbering("1.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:8.7pt)
    show heading.where(level:1):h=>{
      next()
      v(15mm)
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset-floats()
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")){next();front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1cm)}
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{[Lampiran #numbering("1",ns.first()).]}else{numbering("1.1.1",..ns)}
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
