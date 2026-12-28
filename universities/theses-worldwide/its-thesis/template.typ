#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let kind = g("degree_type", d: "Tesis")
  let ug = kind in ("Tugas Akhir","Proyek Akhir")
  let phd = kind == "Disertasi"
  let study = g("program", d: "Teknik Geomatika")
  let designation = if ug {"Sarjana"} else if phd {"Doktor"} else {"Magister"}
  let degree-name = g("degree_name", d: designation)
  let department = g("department", d: "")
  let faculty = g("faculty", d: "")
  let advisors = if named { g("advisor").split("\n").filter(has) } else { () }
  let committee = if named { g("committee").split("\n").filter(has) } else { () }
  let title-en = g("title_en", d: meta.title)
  let pitch = if ug {13.8pt} else {20.7pt}
  let lead = pitch - 12pt
  let next() = pagebreak(weak:true)
  let chapter = state("its-chapter","")
  let phase = state("its-phase",0)
  let new-chapter() = {
    next()
    if not ug {
      metadata("its-blank")
      pagebreak(to:"odd",weak:true)
    }
  }
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"id",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:if ug {(left:30mm,right:20mm,top:30mm,bottom:25mm)}else{(left:40mm,right:30mm,top:35mm,bottom:30mm)},numbering:"i",footer-descent:50%,footer:context {
    let p=phase.get()
    if not (calc.even(here().page()) and query(metadata.where(value:"its-blank")).any(m=>m.location().page()==here().page()) and not query(heading.where(level:1)).any(h=>h.location().page()==here().page() and h.numbering!=none)) {
      if p==1 {align(if ug {right}else{center},counter(page).display("i"))}
      if p==2 {align(if ug {right}else{center},counter(page).display("1"))}
    }
  })
  set par(leading:lead,spacing:lead,first-line-indent:(amount:15mm,all:true),justify:true)
  let single(c) = {
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    c
  }
  let center-line(c,size:12pt,bold:false)=block(width:100%,{
    set par(leading:1.8pt,spacing:1.8pt,justify:false,first-line-indent:0pt)
    align(center,text(size:size,weight:if bold {"bold"}else{"regular"},c))
  })
  let title(c)=center-line(c,bold:true,size:if ug {12pt}else{14pt})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:lead,justify:false,first-line-indent:0pt)
  show heading:set block(above:if ug {lead}else{2*pitch - 12pt},below:lead,sticky:true)
  show heading.where(level:1):set text(size:if ug {12pt}else{14pt})
  show heading.where(level:1):set par(leading:pitch - (if ug {12pt}else{14pt}))
  let front-t(c,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,c))
  let hidden-title(c)={
    show heading: _=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  let logo = {
    if has(s("cover-logo")) {
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(width:20mm)
      align(left,s("cover-logo"))
    }else{v(20mm)}
  }
  let cover(outer:false,en:false)={
    set text(font:latin-sans, size:12pt)
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    let stripe=rgb("0069AC")
    let bg=if ug {stripe} else {rgb(g("faculty_color",d:"231F20"))}
    if outer or not ug {
      place(top+left,dx:if ug {-30mm}else{-40mm},dy:if ug {36mm-30mm}else{55mm-35mm},rect(width:210mm,height:if ug {261mm}else{242mm},fill:bg,stroke:none))
    }
    place(top+left,dx:if ug {-30mm}else{-40mm},dy:if ug {36mm-30mm}else{55mm-35mm},rect(width:210mm,height:4mm,fill:stripe,stroke:none))
    place(top+left,dy:if ug {-20mm}else{-15mm},logo)
    v(if ug {24mm}else{80mm})
    // The cover's text sits below the university stripe. Its color follows the actual cover color.
    let color=if outer or not ug {if not ug and g("faculty_color") in ("FFD700","26AEE4"){black}else{white}}else{black}
    set text(fill:color)
    block(width:100%,{
      strong([#if en {[FINAL PROJECT]}else{upper(kind)} #if has(g("thesis_code")) {[– #g("thesis_code")]}])
      v(13mm)
      text(size:18pt,weight:"bold",upper(if en {title-en}else{meta.title}))
      v(18mm)
      if named {
        strong(upper(names))
        linebreak()
        [NRP #g("student_id")]
        v(10mm)
        [#if en {[Advisor]}else{[DOSEN PEMBIMBING]}]
        for a in advisors {linebreak();a}
      }
      v(8mm)
      [#if en {[Study Program – #g("program_en",d:study)]}else{[PROGRAM #upper(designation)]}]
      if not en {linebreak();[PROGRAM STUDI #upper(study)]}
      if not ug and has(g("specialization")){linebreak();[BIDANG KEAHLIAN #g("specialization")]}
      if has(department){linebreak();[DEPARTEMEN #upper(department)]}
      if has(faculty){linebreak();[FAKULTAS #upper(faculty)]}
      linebreak()
      [INSTITUT TEKNOLOGI SEPULUH NOPEMBER]
      linebreak()
      [SURABAYA]
      linebreak()
      g("date_month").split(" ").last()
    })
  }
  cover(outer:true)
  next()
  if ug {
    phase.update(1)
    counter(page).update(1)
    hidden-title([HALAMAN JUDUL])
  }
  cover()
  next()
  if ug {
    hidden-title([HALAMAN JUDUL BAHASA INGGRIS])
    cover(en:true)
    next()
  }else{
    set page(margin:(inside:40mm,outside:30mm,top:35mm,bottom:30mm))
    phase.update(1)
    counter(page).update(1)
  }
  if named and (advisors.len()>0 or committee.len()>0 or has(s("approval"))) {
    if ug {
      front-t([LEMBAR PENGESAHAN])
      title(upper(meta.title))
      v(8mm)
      title(upper(kind))
    }else{
      hidden-title([LEMBAR PENGESAHAN])
    }
    center-line([#kind disusun untuk memenuhi salah satu syarat memperoleh gelar#linebreak()#degree-name#linebreak()#if ug {[Program Studi #study#linebreak()Departemen #department#linebreak()Fakultas #faculty#linebreak()]}di#linebreak()Institut Teknologi Sepuluh Nopember])
    v(10mm)
    center-line([Oleh: #names])
    center-line([NRP #g("student_id")])
    v(8mm)
    if not ug {
      center-line([Tanggal Ujian: #g("approval_date")])
      center-line([Periode Wisuda: #g("graduation_period")])
    }
    [#if ug {[Disetujui oleh Tim Penguji:]}else{[Disetujui oleh:]}]
    v(8mm)
    let people=advisors+committee
    grid(columns:(1fr,35mm),align:left+top,row-gutter:10mm,column-gutter:8mm,..people.enumerate().map(((i,a))=>(
      [#(i+1). #a #if not ug {[#linebreak()NIP:]}],
      if i < advisors.len() {[Pembimbing #if i>0 {numbering("I",i+1)}]}else{[Penguji]}
    )).flatten())
    if has(s("approval")){s("approval")}
    v(8mm)
    if ug {center-line([SURABAYA#linebreak()#g("date_month")],bold:true)}
    else {align(right,block(width:60mm,[Direktur Program Pascasarjana#linebreak()#v(12mm)#g("director")#linebreak()NIP.]))}
    next()
  }
  let info(rows)=grid(columns:(auto,auto,1fr),align:left+top,column-gutter:6pt,row-gutter:2pt,..rows.map(((a,b))=>(a,[:],b)).flatten())
  if not ug and named and has(s("originality")){block(width:100%,above:6pt,below:6pt,[Formulir orisinalitas ini digunakan pada format tugas/proyek akhir. Untuk tesis atau disertasi, ikuti format pernyataan yang berlaku di program studi.])}
  if ug and named {
    front-t([PERNYATAAN ORISINALITAS])
    [Yang bertanda tangan di bawah ini:]
    v(7mm)
    info((([Nama mahasiswa / NRP],[#names / #g("student_id")]),([Departemen],department),([Dosen Pembimbing / NIP],[#advisors.join("; ") / #g("advisor_id")])))
    v(8mm)
    [dengan ini menyatakan bahwa Tugas Akhir dengan judul “#meta.title” adalah hasil karya sendiri, bersifat orisinal, dan ditulis dengan mengikuti kaidah penulisan ilmiah.]
    parbreak()
    [Bilamana di kemudian hari ditemukan ketidaksesuaian dengan pernyataan ini, maka saya bersedia menerima sanksi sesuai dengan ketentuan yang berlaku di Institut Teknologi Sepuluh Nopember.]
    if has(s("originality")){s("originality")}
    v(20mm)
    grid(columns:(1fr,1fr),align:left+top,column-gutter:16mm,
      [Mengetahui#linebreak()Dosen Pembimbing],
      [Surabaya, #g("approval_date")#linebreak()Mahasiswa,],
      {v(20mm);line(length:90%);linebreak();[NIP.]},
      {v(20mm);line(length:90%);linebreak();[NRP.]})
    next()
  }
  let abstracts(en:false)={
    hidden-title(if en {[ABSTRACT]}else{[ABSTRAK]})
    title(upper(if en{title-en}else{meta.title}))
    v(10mm)
    if named {
      info((([#if en{[Student Name]}else{[Nama mahasiswa]}],names),([NRP],g("student_id")),([#if en{[Advisor]}else{[Pembimbing]}],advisors.join("; "))))
      v(10mm)
    }
    if ug {strong(if en{[Abstract]}else{[Abstrak]})}else{title(if en{[ABSTRACT]}else{[ABSTRAK]})}
    single({
      set par(first-line-indent:(amount:15mm,all:true))
      s(if en{"abstract-en"}else{"abstract"})
      parbreak()
      let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
      if keys.len()>0 {[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #keys.join(", ")]}
    })
    next()
  }
  if has(s("abstract")){abstracts()}
  if has(s("abstract-en")){abstracts(en:true)}
  if named and has(s("acknowledgements")) {front-t([KATA PENGANTAR]);s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    front-t([DAFTAR ISI])
    single({
      show outline.entry.where(level:1): it => {
        let h=it.element
        if h.numbering!=none and h.supplement==[Bab] {
          let n=counter(heading).at(h.location()).first()
          link(h.location(),it.indented([BAB #numbering(if ug {"I"}else{"1"},n)],[#upper(it.body()) #box(width:1fr,repeat[.]) #it.page()]))
        }else{it}
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(c,t)=context if query(t).len()>0{front-t(c);single(outline(title:none,target:t));next()}
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  if has(s("symbols")){front-t([DAFTAR SIMBOL]);single(s("symbols"));next()}
  if has(s("abbreviations")){front-t([DAFTAR SINGKATAN]);single(s("abbreviations"));next()}
  if not ug {
    metadata("its-blank")
    pagebreak(to:"odd",weak:true)
  }
  phase.update(2)
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let reset-floats() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let float-num(n) = {
    if chapter.get()=="" {str(n)} else {[#chapter.get().#n]}
  }
  set figure(numbering:float-num,gap:pitch)
  show figure: set block(above:if ug {pitch}else{2*pitch - 12pt},below:if ug {pitch}else{2*pitch - 12pt})
  show figure.where(kind:image): set figure(supplement:[Gambar])
  show figure.where(kind:table): set figure(supplement:[Tabel])
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption: c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show table.cell: set text(hyphenate:true)
  show table.cell: it=>block(width:100%,inset:(top:3pt,bottom:4pt),it.body)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:1.8pt,spacing:1.8pt)
  set footnote.entry(clearance:15pt)
  show quote.where(block:true): set par(leading:1.8pt,spacing:1.8pt)
  show math.equation.where(block:true):set align(if ug {center}else{left})
  set math.equation(numbering:n=>[(#float-num(n))],supplement:[Persamaan],number-align:right)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 {[BAB #numbering(if ug {"I"}else{"1"},ns.first())#linebreak()]}else{numbering("1.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:if ug {lead}else{2*pitch - 12pt})
    show heading.where(level:1):h=>{
      new-chapter()
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset-floats()
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")) { next(); front-t([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1cm) }
  if has(s("appendix")) {
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 {[Lampiran #numbering("A",ns.first())]} else {numbering("A.1.1",..ns)}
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
    if ns.any(top) {
      let i=ns.position(top)
      let prefix=ns.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      ns.at(i)
      prefix.join()
      ns.slice(i+1).join()
    } else {heading(level:1)[Data tambahan];a}
  }
  if named and has(s("biography")){next();front-t([BIODATA PENULIS]);s("biography")}
}
