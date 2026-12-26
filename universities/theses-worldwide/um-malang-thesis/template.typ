#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let degree=g("degree_type",d:"Skripsi")
  let doctoral=degree=="Disertasi"
  let graduate=doctoral or degree=="Tesis"
  let level=if doctoral{"Doktor"}else if graduate{"Magister"}else if degree=="Tugas Akhir"{"Diploma"}else{"Sarjana"}
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let faculty=if has(g("faculty")){g("faculty")}else if graduate{"Pascasarjana"}else{""}
  let date=if has(g("date")){g("date")}else{g("year")}
  let program=g("program")
  let split(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{split(g("advisor"))}else{()}
  let panel=if named{split(g("committee"))}else{()}
  let chapter=state("um-chapter","")
  let in-app=state("um-app",false)
  let next()=pagebreak(weak:true)
  let marker(k)=query(metadata.where(value:k)).first(default:none)
  let started()={
    let main=marker("um-main")
    main!=none and here().page()>=main.location().page()
  }
  let main-number()=str(here().page() - marker("um-main").location().page() + 1)
  let first-chapter()=query(heading.where(level:1)).any(h=>h.numbering!=none and h.supplement==[Bab] and h.location().page()==here().page())
  let preliminary()={
    let front=marker("um-front")
    if front!=none{here().page() - front.location().page() + 1}else{0}
  }
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  let normal-leading=8.7pt
  let single-leading=1.8pt
  set par(leading:normal-leading,spacing:normal-leading,first-line-indent:(amount:12mm,all:true),justify:false)
  set page(width:210mm,height:if g("paper_choice")=="quarto"{280mm}else{297mm},
    margin:(left:4cm,right:3cm,top:3cm,bottom:3cm),numbering:"i",header-ascent:1cm,footer-descent:1cm - 10pt,
    header:context{
      if started() and not first-chapter(){
        align(right,text(size:10pt,main-number()))
      }
    },
    footer:context{
      if started(){
        if first-chapter(){align(center,move(dx:-5mm,text(size:10pt,main-number())))}
      }else if preliminary()>2{
        align(center,move(dx:-5mm,text(size:10pt,numbering("i",preliminary()))))
      }
    })
  let single(c)={
    set par(leading:single-leading,spacing:single-leading,first-line-indent:0pt,justify:false)
    c
  }
  let ctr(c,bold:false)=block(width:100%,align(center,single(text(weight:if bold{"bold"}else{"regular"},c))))
  let logo(w)={
    if has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      show image:set image(width:w,height:w,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(w)}
  }
  let invisible(c)={
    show heading:_=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  let institution()=ctr([UNIVERSITAS NEGERI MALANG#linebreak()#upper(faculty)#linebreak()#if has(program){[#upper("PROGRAM STUDI "+program)#linebreak()]}#upper(date)],bold:true)
  let cover(with-logo:true)=single({
    v(15mm)
    ctr(upper(meta.title),bold:true)
    v(1fr)
    ctr(upper(degree))
    if not with-logo{
      ctr([Diajukan Kepada#linebreak()Universitas Negeri Malang#linebreak()untuk memenuhi salah satu persyaratan#linebreak()dalam menyelesaikan program #level#linebreak()#program])
    }
    v(1fr)
    if named{ctr([OLEH#linebreak()#upper(names)#linebreak()NIM #id])}
    v(1fr)
    if with-logo{logo(3cm);v(1fr)}
    institution()
  })
  if g("printing")=="print"{
    cover()
    next()
    if has(s("cover-logo")){v(1fr);logo(8cm);v(1fr);next()}
  }
  counter(page).update(1)
  metadata("um-front")
  invisible([HALAMAN JUDUL])
  cover()
  next()
  cover(with-logo:false)
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:normal-leading,spacing:normal-leading,justify:false)
  show heading:set block(above:15.6pt,below:normal-leading,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let signer(role,name)=single({
    role
    v(22mm)
    if has(name){name}else{line(length:65%)}
  })
  if named{
    invisible([LEMBAR PERSETUJUAN PEMBIMBING])
    single({
      [#degree oleh #names ini telah diperiksa dan disetujui untuk diujikan.]
      v(10mm)
      for i in range(if doctoral{3}else{2}){
        [Malang, #g("approval_date")]
        parbreak()
        signer([Pembimbing #numbering("I",i+1)],advisors.at(i,default:""))
        if i < 1{v(12mm)}
      }
      s("advisor-approval")
    })
    next()
    invisible([LEMBAR PERSETUJUAN DAN PENGESAHAN])
    single({
      [#degree oleh #names ini telah dipertahankan di depan dewan penguji pada tanggal #g("defense_date").]
      v(10mm)
      [Dewan Penguji]
      v(5mm)
      for i in range(calc.max(panel.len(),if doctoral{5}else if graduate{4}else{3})){
        let name=panel.at(i,default:"")
        [#box(line(length:40mm)), #if i==0{[Ketua]}else{[Anggota]}]
        parbreak()
        name
        v(9mm)
      }
      grid(columns:(1fr,1fr),align:left+top,column-gutter:10mm,
        signer(if graduate{[Mengesahkan,#linebreak()Direktur Pascasarjana]}else{[Mengesahkan,#linebreak()Dekan #faculty]},g("dean")),
        signer(if graduate{[Mengetahui,#linebreak()Koordinator Program Studi]}else{[Mengetahui,#linebreak()Ketua Jurusan]},g("program_head")))
      s("approval")
    })
    next()
    front([PERNYATAAN KEASLIAN TULISAN])
    single({
      let row(k,v)=(k,[:],v)
      grid(columns:(36mm,3mm,1fr),align:left+top,row-gutter:4pt,
        ..row([Nama],names),..row([NIM],id),..row([Program Studi],program),..row([Fakultas],faculty))
      v(10mm)
      s("originality")
      v(10mm)
      align(right,signer([Malang, #g("approval_date")#linebreak()Yang membuat pernyataan,],names))
    })
    next()
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[SUMMARY]}else{[RINGKASAN]})
      single({
        let title=if en and has(g("title_en")){g("title_en")}else{meta.title}
        if named{
          let author-ref=g("author_reference",d:names)
          [#if has(author-ref){[#author-ref. ]}#if has(g("year")){[#g("year"). ]}#emph(title). #(degree,program,faculty,"Universitas Negeri Malang").filter(has).join(", "). #if advisors.len()>0{[#if en{[Advisors:]}else{[Pembimbing:]} #advisors.join("; ").]}]
          parbreak()
        }
        let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#strong(if en{[Keywords:]}else{[Kata Kunci:]}) #keys.join(", ")];parbreak()}
        set par(first-line-indent:(amount:12mm,all:true))
        a
      })
      next()
    }
  }
  summary()
  summary(en:true)
  if named and has(s("acknowledgements")){
    front([UCAPAN TERIMA KASIH])
    s("acknowledgements")
    v(8pt)
    align(right,names)
    next()
  }
  if has(s("symbols")){front([DAFTAR ISTILAH]);s("symbols");next()}
  context if query(heading.where(outlined:true)).len()>1{
    front([DAFTAR ISI])
    single({
      align(right,[Halaman])
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:4pt,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*5mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listing(label,target,space)=context if query(target).len()>0{
    front(label)
    single({
      align(right,[Halaman])
      show outline.entry:set block(below:space)
      outline(title:none,target:target)
    })
    next()
  }
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true),15.6pt)
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true),8.7pt)
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]),15.6pt)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("um-main")
  counter(heading).update(0)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  reset()
  let fnum(n)=if chapter.get()!=""{[#chapter.get().#n]}else{str(n)}
  set figure(numbering:n=>fnum(n),gap:10pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,grid(columns:(auto,1fr),align:left+top,column-gutter:4pt,strong([#c.supplement #c.counter.display(c.numbering)]),strong(c.body)))
  show figure:set block(above:normal-leading,below:normal-leading)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  // PPKI requires Lanjutan Tabel above each repeated native header.
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption!=none and hd!=none and hd.func()==table.header{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=140mm
      let tw=if equal{available}else{measure(t,width:available).width}
      if measure(t,width:available).height > 110mm{next()}
      set table(stroke:(x,y)=>(top:none,bottom:if y==0{.5pt}else{none}))
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let num=f.caption.counter.at(f.location()).first()
          let prefix=chapter.at(f.location())
          let full=if prefix!=""{[#prefix.#num]}else{str(num)}
          block(width:tw,above:0pt,below:0pt,fill:white,inset:(bottom:15pt),align(left,single(text(size:10pt,[Lanjutan Tabel #full]))))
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
  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt)
  {
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}
      else if g("heading_style")=="letter"{numbering(("A.","1.","a.").at(calc.min(n.len() - 2,2)),n.last())}
      else{numbering("1.1.1.1",..n)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:29.4pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      v(29.4pt,weak:false)
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset()
      upper(h)
    }
    show heading.where(level:2):h=>if g("heading_style")=="letter"{upper(h)}else{h}
    show heading.where(level:4):set text(style:"italic")
    s("body")
  }
  if has(s("bibliography")){
    next()
    front([DAFTAR RUJUKAN])
    render-bib(s("bibliography"),size:12pt,leading:single-leading,hanging-indent:12mm,entry-spacing:normal-leading)
  }
  if has(s("appendix")){
    next()
    in-app.update(true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{
      next()
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      reset()
      h
    }
    let a=s("appendix")
    let c=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if c.any(top){
      let i=c.position(top)
      let prefix=c.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      c.at(i)
      prefix.join()
      c.slice(i+1).join()
    }else{heading(level:1)[Data tambahan];a}
  }
  if named and has(s("biography")){next();front([RIWAYAT HIDUP]);s("biography")}
}
