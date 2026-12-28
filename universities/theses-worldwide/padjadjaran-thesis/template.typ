#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(key, d: "") = meta.at(key, default: d)
  let s(key) = slots.at(key, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let author = if named {meta.authors.map(a => a.name).join(", ")} else {""}
  let choice = g("degree_type", d: "Skripsi")
  let ug = choice == "Skripsi"
  let ms = choice == "Tesis"
  let article = choice == "Disertasi Kumpulan Artikel"
  let phd = not ug and not ms
  let kind = if phd {"Disertasi"} else {choice}
  let level = if ug {"Sarjana"} else if ms {"Magister"} else {"Doktor"}
  let degree = g("degree_name", d: level)
  let city = g("city", d: if article {"Jatinangor"} else {"Bandung"})
  let faculty = g("faculty")
  let program = g("program")
  let advisors = if named {g("advisor").split("\n").filter(has)} else {()}
  let ids = if named {g("advisor_id").split("\n").filter(has)} else {()}
  let phase = state("unpad-phase", 0)
  let chapter = state("unpad-chapter", "")
  let next() = pagebreak(weak: true)
  let lead = 15.6pt
  let titled() = query(heading.where(level: 1)).any(h => h.location().page() == here().page())
  let body-start() = query(metadata.where(value: "unpad-body")).first(default: none)
  let front-start() = query(metadata.where(value: "unpad-front")).first(default: none)
  let front-page() = {
    let a=front-start()
    let b=body-start()
    a!=none and here().page() >= a.location().page() and (b==none or here().page() < b.location().page())
  }
  let folio() = {
    if front-page() {numbering("i",here().page()-front-start().location().page()+if article and named {2}else{3})}
    else {
      let start = body-start()
      if start != none {str(here().page() - start.location().page() + 1)} else {counter(page).display("1")}
    }
  }
  set document(title: meta.title, author: if named {meta.authors.map(a => a.name)} else {()})
  set text(font: latin-serif, lang: "id", fill: black, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 4cm, right: 3cm, top: if article {3cm} else {4cm}, bottom: 3cm), numbering: "i",
    header: context {
      if (front-page() and not article and (not ug or not titled())) or (phase.get() == 2 and not titled()) {
        align(right, folio())
      }
    },
    footer: context {
      if (front-page() and (article or (ug and titled()))) or (phase.get() == 2 and titled()) {
        align(center, folio())
      }
    }
  )
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 12.5mm, all: true), justify: true)
  let centered(c, sz: 12pt, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, leading: sz*.15, spacing: sz*.15, justify: false)
    align(center, text(size: sz, weight: if bold {"bold"} else {"regular"}, c))
  })
  let single(c) = {
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
    c
  }
  let logo(size) = {
    if has(s("cover-logo")) {
      show figure: set figure(outlined: false)
      show figure: f => f.body
      show image: set image(height: size, fit: "contain")
      align(center, s("cover-logo"))
    } else {v(size)}
  }
  let cover(outer: true) = single({
    if phd and not article and has(g("dissertation_code")) {align(right, emph(g("dissertation_code")))}
    v(if ug {20mm} else if article {2mm} else {6mm})
    centered(upper(meta.title), sz: if ug {14pt} else if article {14pt} else {16pt}, bold: true)
    if ug and has(g("subtitle")) {
      v(15mm)
      centered(upper(g("subtitle")), sz: 12pt)
    }
    if phd and has(g("title_en")) {
      v(4mm)
      centered(if article {emph(upper(g("title_en")))} else {upper(g("title_en"))}, sz: 14pt, bold: true)
    }
    if ug {
      v(8mm)
      centered([SKRIPSI])
      v(4mm)
      centered([diajukan untuk menempuh ujian sarjana#linebreak()pada #faculty#linebreak()Universitas Padjadjaran])
      v(8mm)
      if named {
        centered(upper(author))
        centered([NPM #g("student_id")])
      }
    } else {
      if named {
        v(5mm)
        centered([Oleh#linebreak()#if article {underline(upper(author))} else {author}#linebreak()NPM #g("student_id")], bold: true)
      }
      v(5mm)
      centered(upper(kind), bold: true)
      v(3mm)
      if phd {
        centered([Untuk memperoleh gelar #degree#linebreak()pada Universitas Padjadjaran#linebreak()dengan wibawa Rektor Universitas Padjadjaran#linebreak()#g("rector")#linebreak()dipertahankan pada tanggal #if named {g("defense_date")}#linebreak()di Universitas Padjadjaran], sz: 10pt, bold: true)
      } else {
        centered([Untuk memenuhi salah satu syarat ujian#linebreak()Guna memperoleh gelar #degree#linebreak()Program Pendidikan Magister Program Studi #program#linebreak()#if has(g("specialization")) {[Konsentrasi #g("specialization")]}], sz: 10pt, bold: true)
      }
    }
    v(4mm)
    if not article or outer {logo(if article {70mm} else if ug {32mm} else {26mm})}
    else {v(12mm)}
    v(1fr)
    centered([UNIVERSITAS PADJADJARAN#linebreak()#if ug or article {[#upper(faculty)#linebreak()]}#if article {[PROGRAM STUDI S-3 #upper(program)#linebreak()]}#upper(city)#linebreak()#g("year")], sz: if article {12pt} else if ug {12pt} else {14pt}, bold: not ug)
  })
  cover()
  next()
  counter(page).update(1)
  cover(outer: false)
  next()
  let sig(i, label, line-first: false) = block(width: 100%, {
    if not line-first {centered(label)}
    v(13mm)
    if not article {line(length: 75%, stroke: .5pt)}
    centered(advisors.at(i, default: ""))
    if article or ug {centered([NIP #ids.at(i, default: "")])}
    if line-first {centered(label)}
  })
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(leading: lead, spacing: lead, first-line-indent: 0pt, justify: false)
  show heading: set block(above: 2*lead+12pt, below: lead, sticky: true)
  let front(c, outlined: true, below: lead) = {
    show heading: set align(center)
    show heading: set block(above: 0pt, below: below, sticky: true)
    heading(level: 1, numbering: none, outlined: outlined, c)
  }
  if article {phase.update(1);metadata("unpad-front")}
  if named {
    single({
      if ug {
        grid(columns:(42mm, auto, 1fr), align:left+top, column-gutter:8pt,row-gutter:8mm,
          [JUDUL],[:],upper(meta.title),
          [SUBJUDUL],[:],upper(g("subtitle")),
          [PENYUSUN],[:],upper(author),
          [NPM],[:],g("student_id"))
        v(18mm)
        centered([#city, #g("approval_date")])
        v(9mm)
        centered([Mengetahui :])
        align(center, block(width: 65%, sig(0,[Pembimbing Utama,])))
        v(6mm)
        grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,
          sig(1,[Pembimbing Pendamping,]),sig(2,[Pembimbing Pendamping,]))
      } else {
        if article {centered([LEMBAR PENGESAHAN],bold:true);v(5mm)}
        centered(upper(meta.title),sz:14pt,bold:true)
        if phd and not article and has(g("title_en")) {v(4mm);centered(upper(g("title_en")),sz:14pt,bold:true)}
        v(8mm)
        centered([Oleh#linebreak()#author#linebreak()Nomor Pokok Mahasiswa (NPM) #g("student_id")],bold:true)
        v(7mm)
        centered(upper(kind),bold:true)
        centered([Untuk memenuhi salah satu syarat guna memperoleh gelar #degree#linebreak()#if ms {[Program Pendidikan Magister Program Studi #program#linebreak()]}telah disetujui oleh #if phd {[Tim Promotor]}else{[Tim Pembimbing]} pada tanggal seperti tertera di bawah ini],sz:if article {12pt}else{10pt},bold:not article)
        v(6mm)
        centered([#city, #g("approval_date")])
        v(5mm)
        if phd {
          align(center,block(width:65%,sig(0,[Ketua Tim Promotor],line-first:not article)))
          v(9mm)
          grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,
            sig(1,[Anggota Tim Promotor],line-first:not article),sig(2,[Anggota Tim Promotor],line-first:not article))
        } else {
          grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,
            sig(0,[Ketua Tim Pembimbing],line-first:true),sig(1,[Anggota Tim Pembimbing],line-first:true))
        }
      }
      if has(s("approval")) {s("approval")}
    })
    next()
  } else {counter(page).update(3)}
  phase.update(1)
  if not article {metadata("unpad-front")}
  if named and article and has(g("committee")) {
    front([PENETAPAN PANITIA PENGUJI],outlined:false)
    [Tanggal ujian: #g("defense_date")]
    for (i,p) in g("committee").split("\n").filter(has).enumerate(){parbreak();[#if i==0{[Ketua:]}else{[Anggota:]} #p]}
    next()
  }
  if named and (not ug or has(s("originality"))) {
    front([PERNYATAAN],outlined:not article)
    if has(s("originality")) {s("originality")} else {[Saya menyatakan bahwa karya ilmiah ini adalah hasil penelitian saya sendiri dan setiap sumber serta kontribusi pihak lain telah diakui sesuai dengan ketentuan akademik yang berlaku.]}
    if article and has(s("gen-ai")) {parbreak();s("gen-ai")}
    v(10mm)
    align(right,block(width:55%,{
      [#city, #g("approval_date")#linebreak()Yang membuat pernyataan,]
      v(15mm)
      [#author#linebreak()NPM #g("student_id")]
    }))
    next()
  }
  if named and not article and has(s("similarity")) {front([PERNYATAAN SIMILARITAS]);s("similarity");next()}
  if named and not article and has(s("gen-ai")) {front([PERNYATAAN PENGGUNAAN GEN-AI]);s("gen-ai");next()}
  let preface() = {
    if named and (has(s("preface")) or has(s("acknowledgements"))) {
      front([KATA PENGANTAR],outlined:not article)
      if has(s("preface")) {s("preface")}
      if has(s("acknowledgements")) {parbreak();s("acknowledgements")}
      next()
    }
  }
  let abstract-page(en:false) = {
    let content = s(if en {"abstract-en"} else {"abstract"})
    if has(content) {
      front(if en {if not ug{emph([ABSTRACT])}else{[ABSTRACT]}} else {[ABSTRAK]},outlined:not article,below:if article{15.6pt}else{43.2pt})
      if article {
        centered(if en {emph(upper(g("title_en",d:meta.title)))}else{upper(meta.title)},bold:true)
        if named {v(5mm);centered([#if en{[By]}else{[Oleh]}#linebreak()#author#linebreak()NPM #g("student_id")#linebreak()PROGRAM STUDI S-3 #upper(program)],bold:true)}
        v(27.6pt)
      }
      set text(style:if en and not ug {"italic"}else{"normal"})
      let a-lead = if ug {8.7pt}else{1.8pt}
      set par(leading:a-lead,spacing:a-lead,first-line-indent:if article{0pt}else{(amount:12.5mm,all:true)})
      content
      parbreak()
      let keys = if en {meta.keywords_en_list}else{meta.keywords_list}
      if keys.len()>0 {
        if article{v(13.8pt)}
        align(left,[#strong(if en{[Keywords:]}else{[Kata Kunci:]}) #keys.join(", ")])
      }
      next()
    }
  }
  if ug {preface();abstract-page();abstract-page(en:true)} else if article {abstract-page();abstract-page(en:true);preface()} else {abstract-page(en:true);abstract-page();preface()}
  context if query(heading.where(outlined:true)).len()>0{
    front([DAFTAR ISI],outlined:false)
    if article {align(right,[Halaman])}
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
  let listof(c,t)=context if query(t).len()>0{
    front(c)
    if article{grid(columns:(1fr,auto),align:(left,right),if t==figure.where(kind:table,outlined:true){[Tabel]}else{[Gambar]},[Halaman]);v(13.8pt)}
    single(outline(title:none,target:t))
    next()
  }
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  let list-appendix() = context if query(heading.where(supplement:[Lampiran])).len()>0{front([DAFTAR LAMPIRAN]);single(outline(title:none,target:heading.where(supplement:[Lampiran]),depth:1));next()}
  if article and has(s("abbreviations")){front([DAFTAR SINGKATAN]);single(s("abbreviations"));next()}
  if has(s("symbols")){front(if article {[DAFTAR NOTASI]}else{[DAFTAR LAMBANG]});single(s("symbols"));next()}
  if not article and has(s("abbreviations")){front([DAFTAR SINGKATAN]);single(s("abbreviations"));next()}
  if not article and has(s("terms")) {block(width:100%,above:6pt,below:6pt,[Daftar istilah dicetak dalam mode Disertasi Kumpulan Artikel. Pilih mode tersebut pada jenis naskah.])}
  if article and has(s("terms")){front([DAFTAR ISTILAH]);single(s("terms"));next()}
  list-appendix()
  phase.update(2)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("unpad-body")
  counter(heading).update(0)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let fnum(n,sep:".")=if chapter.get()==""{str(n)}else{[#chapter.get()#sep#n]}
  set figure(numbering:n=>fnum(n),gap:lead)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[  ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if article{center}else{left},c))
  show figure.where(kind:table):set align(center)
  show figure.where(kind:image):set align(center)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show table.cell:set text(hyphenate:true)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  set table(align:left+top)
  show figure.where(kind:table):f=>{
    if article{set table(stroke:.5pt);f}else{f}
  }
  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan],number-align:right)
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{if article{[BAB #numbering("I",ns.first()) ]}else{[BAB #numbering("I",ns.first())#linebreak()]}}else{numbering("1.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:if article{lead}else{2*lead+12pt})
    show heading.where(level:1):h=>{
      next()
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset-floats()
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")){next();front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1cm)}
  if named and (not phd or article) and has(s("dalil")) {block(width:100%,above:6pt,below:6pt,[Dalil dicetak pada disertasi doktor dalam format monograf. Pilih jenis disertasi tersebut.])}
  if named and phd and not article and has(s("dalil")){next();front([DALIL]);s("dalil")}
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
  if named and has(s("biography")){next();front(if article {[DAFTAR RIWAYAT HIDUP]}else{[RIWAYAT HIDUP]});s("biography")}
}
