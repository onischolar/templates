#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let level=g("degree_type",d:"S1")
  let work=if level=="S3"{"Disertasi"}else if level=="S2"{"Tesis"}else{"Skripsi"}
  let qualification=if level=="S3"{"Doktor"}else if level=="S2"{"Magister"}else{"Sarjana"}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let ug=level=="S1"
  let year=g("year")
  let city=g("city",d:"Medan")
  let title-en=if has(g("title_en")){g("title_en")}else{meta.title}
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let short=g("program_short")
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=13.8pt*(if ug{2}else{1.5}) - 12pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.7mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context {
    if not page-here("unnumbered"){
      if not main(){align(center,counter(page).display("i"))}
      else if page-here("chapter-start"){align(if ug{center}else{right},counter(page).display("1"))}
    }
  }
  let header()=context {
    if main() and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  }
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:if ug{4cm}else{3cm},bottom:3cm),numbering:"i",header:header(),footer:footer(),header-ascent:1.5cm,footer-descent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:43.1mm,height:43.1mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(43.1mm)}
  }
  let institution()=ctr(if ug{[PROGRAM STUDI STRATA 1 #upper(program)#linebreak()FAKULTAS EKONOMI DAN BISNIS#linebreak()UNIVERSITAS SUMATERA UTARA#linebreak()MEDAN#linebreak()#year]}else{[#if level=="S3"{[PROGRAM DOKTOR ]}#upper(program)#linebreak()SEKOLAH PASCASARJANA#linebreak()UNIVERSITAS SUMATERA UTARA#linebreak()MEDAN#linebreak()#year]},bold:true)
  let identity()=if named and has(names){ctr(if ug{[OLEH]}else{[Oleh]},bold:ug);v(4mm);ctr(if ug{upper(names)}else{names},bold:true);ctr([#id#if has(short){[/#short]}],bold:true)}
  metadata("unnumbered")
  if ug{ctr([SKRIPSI],bold:true);v(12pt);ctr(upper(meta.title),bold:true)}else{ctr(upper(meta.title),bold:true);v(14mm);ctr(upper(work),bold:true)}
  v(if ug{20mm}else{12mm})
  identity()
  v(1fr)
  logo()
  v(1fr)
  institution()
  next()
  counter(page).update(1)
  if not ug{
    metadata("unnumbered")
    ctr(upper(meta.title),bold:true)
    v(18mm)
    ctr(upper(work),bold:true)
    v(16mm)
    ctr([Diajukan sebagai salah satu syarat untuk memperoleh gelar #degree dalam Program Studi #program pada Sekolah Pascasarjana Universitas Sumatera Utara])
    v(20mm)
    identity()
    v(1fr)
    institution()
    next()
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:if ug{spacing}else{single},spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:if ug{spacing+12pt}else{spacing},sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let fields(..kv)=compact(grid(columns:(47mm,3mm,1fr),align:left+top,row-gutter:5pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let sig(role,n)=compact({v(19mm);ctr(if has(n){n}else{line(length:45mm)},bold:true);ctr(role)})
  let mysign()=align(right,compact([#city, #g("approval_date")#linebreak()Penulis#v(24mm)#names]))
  if named and not ug{
    front([PERNYATAAN])
    ctr(upper(meta.title),bold:true)
    v(15mm)
    if has(s("originality")){s("originality")}else{[Dengan ini penulis menyatakan bahwa #lower(work) ini merupakan hasil karya sendiri. Sumber kutipan dari karya orang lain telah dicantumkan sesuai norma, kaidah, dan etika penulisan ilmiah.]}
    v(8mm)
    mysign()
    next()
    {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[LEMBAR PENGESAHAN]}
    fields(([Judul #work],meta.title),([Nama Mahasiswa],names),([Nomor Induk Mahasiswa],id),([Program Studi],program))
    v(18mm)
    ctr([Menyetujui,],bold:true)
    if level=="S3"{
      sig([Promotor],advisors.at(0,default:""))
      grid(columns:(1fr,1fr),column-gutter:8mm,sig([Co-Promotor],advisors.at(1,default:"")),sig([Co-Promotor],advisors.at(2,default:"")))
    }else{
      ctr([Komisi Pembimbing],bold:true)
      grid(columns:(1fr,1fr),column-gutter:8mm,sig([Ketua],advisors.at(0,default:"")),sig([Anggota],advisors.at(1,default:"")))
    }
    v(8mm)
    grid(columns:(1fr,1fr),column-gutter:8mm,sig([Ketua Program Studi],g("program_head")),sig([Direktur Sekolah Pascasarjana],g("dean")))
    v(9mm)
    compact([Tanggal Lulus: #g("defense_date")])
    s("approval")
    next()
    {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[LEMBAR PENETAPAN PANITIA PENGUJI]}
    compact([Telah diuji pada])
    if level=="S3"{fields(([Ujian Tertutup Tanggal],g("closed_defense_date")),([Ujian Terbuka Tanggal],g("defense_date")))}else{fields(([Tanggal],g("defense_date")))}
    line(length:100%)
    v(1fr)
    compact(strong([PANITIA PENGUJI #upper(work)]))
    fields(([Ketua],g("examiner_head")),([Anggota],compact({for (i,n) in committee.enumerate(){[#str(i+1). #n];parbreak()}})))
    s("examination")
    next()
  }
  if ug and named and has(s("approval")){
    metadata("unnumbered")
    ctr([LEMBAR PENGESAHAN],bold:true)
    fields(([Judul Skripsi],meta.title),([Nama Mahasiswa],names),([NIM],id),([Program Studi],program))
    v(12mm)
    s("approval")
    grid(columns:(1fr,1fr),column-gutter:8mm,sig([Dosen Pembimbing],advisors.at(0,default:"")),sig([Dosen Penguji I],committee.at(0,default:"")))
    grid(columns:(1fr,1fr),column-gutter:8mm,sig([Dosen Penguji II],committee.at(1,default:"")),sig([Ketua Program Studi],g("program_head")))
    sig([Dekan],g("dean"))
    next()
    counter(page).update(1)
  }
  if ug and named and has(s("originality")){metadata("unnumbered");ctr([PERNYATAAN],bold:true);s("originality");mysign();next();counter(page).update(1)}
  if not ug and has(s("symbols")){front([DAFTAR SINGKATAN]);compact(s("symbols"));next()}
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      if ug{
        front(if en{[ABSTRACT]}else{[ABSTRAK]})
        ctr(upper(if en{title-en}else{meta.title}),bold:true)
      }else{
        ctr(upper(if en{title-en}else{meta.title}),bold:true)
        v(12mm)
        front(if en{[ABSTRACT]}else{[ABSTRAK]})
      }
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if en and not ug{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #if not ug{k.sorted().join(", ")}else{k.join(", ")}]}
      next()
    }
  }
  summary()
  summary(en:true)
  if named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  if not ug and named and has(s("biography")){front([RIWAYAT HIDUP]);s("biography");next()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:single,spacing:single)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        let chapter=e.level==1 and x.supplement==[Bab]
        block(width:100%,above:if chapter{if ug{single+6pt}else{15.6pt}}else{0pt},below:if chapter or e.level>1{single}else if ug{6pt}else{spacing},link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:3)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:if ug{single}else{spacing});if ug{align(right,[Halaman])};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if ug and has(s("symbols")){front([DAFTAR SINGKATAN]);s("symbols");next()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:4pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:if ug{linebreak()}else{[ ]})
  show figure.where(kind:table):set figure.caption(position:top,separator:if ug{linebreak()}else{[ ]})
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    if ug{block(width:100%,sticky:c.position==top,align(center,strong(c)))}
    else if c.numbering==none{block(width:100%,sticky:c.position==top,align(center,c))}
    else{
      let prefix=[#c.supplement #numbering(c.numbering,..c.counter.get()) #h(3pt)]
      let long=measure([#prefix#c.body]).width>140mm
      block(width:100%,sticky:c.position==top,align(center,if long{grid(columns:(auto,1fr),align:left+top,prefix,c.body)}else{c}))
    }
  }
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top)
  show table.cell:set text(size:if ug{10pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show table.cell:c=>block(width:100%,inset:3pt,align(if c.y==0{center+top}else{left+top},c.body))
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if ug and f.caption!=none and hd!=none and hd.func()==table.header{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=140mm
      let tw=if equal{available}else{measure(t,width:available).width}
      set table(stroke:(x,y)=>(top:none,bottom:if y==0{.5pt}else{none}))
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let num=f.caption.counter.at(f.location()).first()
          let chap=counter(heading).at(f.location()).first()
          let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
          let prefix=if appendix{numbering("A",chap)}else{str(chap)}
          block(width:tw,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(left,compact([Lanjutan Tabel #prefix.#num])))
        }else{[]}
        let gap=if continued{measure(cap,width:tw).height}else{0pt}
        block(width:if equal{tw*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,cap)}
            place(top+left,dy:gap,line(length:tw,stroke:.5pt))
          }
          if continued{v(gap,weak:false)}
          block(width:100%,inset:2pt,align(if head{center+top}else{left+top},c.body))
        })
      }
      f
    }else{f}
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:12pt)
    show heading.where(level:1):set block(above:0pt,below:if ug{spacing+12pt}else{spacing},sticky:true)
    show heading.where(level:1):h=>{
      next()
      metadata("chapter-start")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      upper(h)
    }
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else if n.len()<=3{numbering("1.1.1",..n)}else{numbering("a.",n.last())}},supplement:[Bab])
    s("body")
  }
  if has(s("bibliography")){next();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:if ug{6pt}else{single})}
  if has(s("appendix")){
    next()
    metadata("appendix-start")
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{next();metadata("chapter-start");counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  if ug and named and has(s("biography")){next();metadata("chapter-start");front([DAFTAR RIWAYAT HIDUP]);s("biography")}

  if (ug) and not meta.is_blind and ("examination",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "id" { "Lampiran panitia penguji tidak dimuat dalam keluaran S1. Pilih S2 atau S3 untuk meninjaunya." } else { "The examination committee attachment is not part of an S1 export. Choose S2 or S3 to review it." }))
  }
}
