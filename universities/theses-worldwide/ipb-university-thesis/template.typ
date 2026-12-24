#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")}else{""}
  let kind = g("degree_type",d:"Skripsi")
  let ug = kind == "Skripsi"
  let phd = kind == "Disertasi"
  let series = not ug and g("model",d:"I")=="II"
  let advisors = if named {g("advisor").split("\n").filter(has)}else{()}
  let short-advisors = if named and has(g("advisor_short")){g("advisor_short").split("\n").filter(has)}else{advisors}
  let committee = if named {g("committee").split("\n").filter(has)}else{()}
  let promotion = if named {g("promotion_committee").split("\n").filter(has)}else{()}
  let date = g("date_month")
  let year = date.split(" ").last()
  let title-en = g("title_en",d:meta.title)
  let next() = pagebreak(weak:true)
  let phase = state("ipb-phase",0)
  let major() = {
    next()
    metadata("ipb-blank")
    pagebreak(to:"odd",weak:true)
  }
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"id",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:1cm,all:true),justify:true)
  set page(paper:"a4",margin:(inside:4cm,outside:3cm,top:3cm,bottom:3cm),numbering:"i",footer:[],header-ascent:50%,header:context {
    let p=phase.get()
    let blank=calc.even(here().page()) and query(metadata.where(value:"ipb-blank")).any(m=>m.location().page()==here().page())
    let opening=query(heading.where(level:1)).any(h=>h.location().page()==here().page()) or query(metadata.where(value:"ipb-main-start")).any(m=>m.location().page()==here().page())
    if not blank {
      if p==2 and phd {
        let toc=query(metadata.where(value:"ipb-toc-start"))
        if toc.len()>0 and here().page()>=toc.first().location().page() {
          align(if calc.even(here().page()){left}else{right},numbering("i",here().page()-toc.first().location().page()+1))
        }
      } else if p==3 and not opening {
        align(if calc.even(here().page()){left}else{right},counter(page).display("1"))
      }
    }
  })
  let normal(c)={
    set par(first-line-indent:0pt,justify:false)
    c
  }
  let center-line(c,size:14pt,bold:true)=block(width:100%,{
    set par(leading:2.1pt,spacing:2.1pt,first-line-indent:0pt,justify:false)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show heading:set block(above:13.8pt,below:1.8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set par(leading:2.1pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  let front-title(c,outlined:false)=align(center,heading(level:1,numbering:none,outlined:outlined,c))
  let front(k,c)=if has(s(k)){front-title(c);s(k);next()}
  let logo = {
    if has(s("cover-logo")){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(width:25mm)
      align(center,s("cover-logo"))
    }else{v(25mm)}
  }
  v(10mm)
  logo
  v(12mm)
  center-line([INSTITUT PERTANIAN BOGOR])
  v(17mm)
  center-line(upper(meta.title))
  v(18mm)
  center-line(upper(kind))
  v(1fr)
  if named {
    center-line(upper(names))
    if has(g("student_id")){center-line(g("student_id"))}
  }
  v(1fr)
  if has(g("faculty")){center-line(upper(g("faculty")))}
  if has(g("program")){center-line(upper(g("program")))}
  center-line([BOGOR])
  if has(year){center-line(year)}
  v(13mm)
  next()
  if named and (has(names) or has(s("originality"))) {
    front-title([PERNYATAAN MENGENAI #upper(kind), SUMBER INFORMASI, PENGGUNAAN AI, DAN PELIMPAHAN HAK CIPTA])
    // Only print a declaration supplied or explicitly completed by the author.
    if has(s("originality")){
      s("originality")
      if has(g("ai_declaration")) {parbreak();g("ai_declaration")}
    }else{
      [Dengan ini saya menyatakan bahwa #lower(kind) dengan judul “#meta.title” merupakan salah satu syarat untuk memperoleh gelar#if has(g("degree_name")){[ #g("degree_name")]}#if has(g("program")){[ pada Program Studi #g("program"),]}#if has(g("faculty")){[ #g("faculty"),]} di Institut Pertanian Bogor. Karya ini adalah karya saya dengan arahan dari dosen pembimbing dan belum diajukan dalam bentuk apa pun kepada perguruan tinggi mana pun. Sumber informasi dari karya penulis lain telah disebutkan dalam teks dan dicantumkan dalam Daftar Pustaka.]
      if has(g("ai_declaration")){parbreak();g("ai_declaration")}
      parbreak()
      [Dengan ini saya melimpahkan hak cipta dari karya tulis saya kepada Institut Pertanian Bogor.]
    }
    align(right,normal([Bogor, #date#linebreak()#v(12mm)#names#linebreak()#g("student_id")]))
    v(1fr)
    center-line([© Hak Cipta milik IPB, #year#linebreak()Hak Cipta dilindungi Undang-Undang],size:12pt,bold:false)
    text(style:"italic",[
      Dilarang mengutip sebagian atau seluruh karya tulis ini tanpa mencantumkan atau menyebutkan sumbernya. Pengutipan dibolehkan untuk pendidikan, penelitian, penulisan ilmiah, pelaporan, kritik, dan peninjauan masalah sepanjang tidak merugikan IPB.
      Dilarang mengumumkan atau memperbanyak karya ini tanpa izin IPB.
    ])
    next()
  }
  phase.update(1)
  counter(page).update(1)
  let intro(en:false)={
    block(width:100%,{
      set par(first-line-indent:0pt,justify:true)
      [#if named{[#upper(names). ]}#if en{title-en}else{meta.title}. #if named and short-advisors.len()>0 {if en{[Supervised by ]}else{[Dibimbing oleh ]}; upper(short-advisors.join(if en{" and "}else{" dan "}));[.]}]
    })
  }
  if has(s("highlights")) or has(s("highlights-en")) {
    if has(s("highlights")){
      front-title([SOROTAN])
      intro()
      v(13.8pt)
      s("highlights")
    }
    if has(s("highlights-en")){
      v(if has(s("highlights")){25mm}else{0pt})
      front-title([HIGHLIGHTS])
      intro(en:true)
      v(13.8pt)
      s("highlights-en")
    }
    next()
  }
  if has(s("visual-summary")) or has(s("visual-summary-en")) {
    let visual(k,c,t)={
      front-title(c)
      v(6pt)
      {
        show figure:set figure(outlined:false)
        show figure:f=>f.body
        align(center,s(k))
      }
      if has(t){v(6pt);center-line(t,size:12pt)}
      v(8pt)
    }
    if has(s("visual-summary")) {visual("visual-summary",if ug{[ABSTRAK GRAFIS]}else{[RINGKASAN VISUAL]},g("visual_title"))}
    if has(s("visual-summary-en")) {visual("visual-summary-en",if ug{[GRAPHICAL ABSTRACT]}else{[GRAPHICAL SUMMARY]},g("visual_title_en"))}
    next()
  }
  let abstract(en:false)={
    let key=if en{"abstract-en"}else{"abstract"}
    if has(s(key)) {
      front-title(if ug{if en{[ABSTRACT]}else{[ABSTRAK]}}else{if en{[SUMMARY]}else{[RINGKASAN]}})
      v(13.8pt)
      intro(en:en)
      parbreak()
      s(key)
      parbreak()
      let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
      if keys.len()>0 {normal([#if en{[Keywords:]}else{[Kata kunci:]} #keys.join(", ")])}
    }
  }
  if has(s("abstract")) {abstract();if not ug{next()}else if has(s("abstract-en")){v(12pt)}}
  if has(s("abstract-en")){abstract(en:true);next()}else if ug and has(s("abstract")){next()}
  if named and (committee.len()>0 or promotion.len()>0){
    v(1fr)
    normal({
      [#if phd{[Penguji Luar Komisi Pembimbing pada Ujian Tertutup Disertasi:]}else{[Tim Penguji pada Ujian #kind:]}]
      for (i,a) in committee.enumerate(){linebreak();[#(i+1). #a]}
      if phd and promotion.len()>0{
        v(12pt)
        [Penguji Luar Komisi Pembimbing pada Sidang Promosi Terbuka Disertasi:]
        for (i,a) in promotion.enumerate(){linebreak();[#(i+1). #a]}
      }
    })
    v(10mm)
    next()
  }
  if named and (advisors.len()>0 or has(s("approval"))){
    normal(grid(columns:(auto,auto,1fr),align:left+top,column-gutter:6pt,row-gutter:4pt,[Judul #kind],[:],meta.title,[Nama],[:],names,[NIM],[:],g("student_id")))
    v(20mm)
    center-line([Disetujui oleh],size:12pt,bold:false)
    let sig(label,name)=normal(grid(columns:(1fr,40mm),align:left+top,column-gutter:10mm,
      [#label#linebreak()#name],{v(13mm);line(length:100%,stroke:0.5pt)}))
    for (i,a) in advisors.enumerate() {
      v(8mm)
      sig([Pembimbing #numbering("1",i+1):],a)
    }
    v(15mm)
    center-line([Diketahui oleh],size:12pt,bold:false)
    if has(g("program_head")){v(8mm);sig(if ug{[Ketua Departemen:]}else{[Ketua Program Studi:]},g("program_head"))}
    if not ug and has(g("dean")){v(8mm);sig([Dekan Fakultas/Sekolah:],g("dean"))}
    if has(s("approval")){s("approval")}
    v(1fr)
    normal([Tanggal Ujian: #g("defense_date") #h(1fr) #if ug{[Tanggal Lulus:]}else{[Tanggal Pengesahan:]} #g("approval_date")])
    if phd and has(g("promotion_date")){normal([Tanggal Sidang Promosi: #g("promotion_date")])}
    next()
  }
  phase.update(2)
  if not ug and not phd {counter(page).update(1)}
  if named and has(s("acknowledgements")) {
    front-title([PRAKATA])
    s("acknowledgements")
    align(right,normal([Bogor, #date#linebreak()#v(10mm)#names]))
    next()
  }
  if phd{counter(page).update(1)}
  metadata("ipb-toc-start")
  context if query(heading.where(outlined:true)).len()>0{
    front-title([DAFTAR ISI],outlined:not phd)
    normal({
      show outline.entry:it=>{
        let el=it.element
        if el.func()!=heading or el.supplement!=[Lampiran]{
          block(width:100%,link(el.location(),grid(columns:(1fr,12mm),align:(left,right),column-gutter:4pt,
            [#h((it.level - 1)*5mm)#it.prefix() #if it.level==1 {upper(it.body())}else{it.body()}],it.page())))
        }
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(c,t)=context if query(t).len()>1{
    front-title(c,outlined:true)
    normal({
      show outline.entry:it=>{
        let el=it.element
        let n=if el.func()==figure {el.counter.at(el.location()).first()}else{counter(heading).at(el.location()).first()}
        block(width:100%,link(el.location(),grid(columns:(8mm,1fr,12mm),align:(left,left,right),column-gutter:4pt,str(n),it.body(),it.page())))
      }
      outline(title:none,target:t)
    })
    v(27.6pt)
  }
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listof([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  major()
  phase.update(3)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("ipb-main-start")
  counter(heading).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show table.cell:set text(hyphenate:true)
  show table.cell:it=>block(width:100%,inset:(top:3pt,bottom:4pt),it.body)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Persamaan],number-align:right)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{numbering("I",ns.first())}
      else if series{numbering("I.1.1.1",..ns)}
      else{numbering("1.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:1.8pt)
    show heading.where(level:1):h=>{
      major()
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")){
    major()
    front-title([DAFTAR PUSTAKA],outlined:true)
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1cm)
  }
  if has(s("appendix")){
    major()
    front-title([LAMPIRAN],outlined:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Lampiran #numbering("1.1.1",..n.pos())],supplement:[Lampiran])
    show heading.where(level:1):set align(left)
    show heading.where(level:1):set block(above:13.8pt,below:1.8pt)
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
  if named and has(s("biography")){
    major()
    front-title([RIWAYAT HIDUP],outlined:true)
    s("biography")
  }
}
