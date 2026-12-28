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
  let city=g("city",d:"Jakarta")
  let title-en=if has(g("title_en")){g("title_en")}else{meta.title}
  let program-en=if has(g("program_en")){g("program_en")}else{program}
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let advisor-ids=if named{lines(g("advisor_id"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=13.8pt*(if ug{2}else{1.5}) - 12pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.7mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let footer()=context {
    if not page-here("unnumbered") {
      let n=counter(page).get().first()
      if page-here("chapter-start") or not query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page()){
        align(center,counter(page).display(if query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page()){"1"}else{"i"}))
      }else if not ug{
        align(if calc.odd(n){right}else{left},counter(page).display(if query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page()){"1"}else{"i"}))
      }
    }
  }
  let header()=context {
    if ug and not page-here("chapter-start") and query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page()){
      align(right,counter(page).display(if query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page()){"1"}else{"i"}))
    }
  }
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:if ug{4cm}else{3cm},bottom:3cm),numbering:"i",header:header(),footer:footer())
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let cover(en:false,inner:false)={
    metadata("unnumbered")
    ctr(upper(if en{title-en}else{meta.title}),bold:true,size:14pt)
    v(if ug{17mm}else{12mm})
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:if ug{60mm}else{46.5mm},height:if ug{60mm}else{46mm},fit:"contain")
      align(center,s("cover-logo"))
    }else{v(if ug{60mm}else{46mm})}
    v(10mm)
    if ug{
      ctr(if en{[Prepared as one of the requirements to obtain a Bachelor's Degree of #program-en Study Program]}else{[Disusun Sebagai Salah Satu Persyaratan Untuk Memperoleh Gelar #degree pada Fakultas Ekonomi dan Bisnis Universitas Negeri Jakarta]})
      v(10mm)
      if named{ctr(if en{[By:]}else{[Oleh:]});v(5mm);ctr(upper(names),bold:true);v(5mm);ctr([NIM: #id])}
      v(12mm)
      ctr(if en{[STATE UNIVERSITY OF JAKARTA#linebreak()FACULTY OF ECONOMICS AND BUSINESS#linebreak()#upper(program-en) STUDY PROGRAM#linebreak()#year]}else{[UNIVERSITAS NEGERI JAKARTA#linebreak()FAKULTAS EKONOMI DAN BISNIS#linebreak()PROGRAM STUDI #upper(program)#linebreak()#year]},bold:true)
    }else{
      if named{ctr(upper(names),bold:true);ctr(id,bold:true)}
      v(12mm)
      if not inner{ctr([#work yang Ditulis untuk Memenuhi Sebagian Persyaratan untuk Mendapatkan Gelar #qualification]);v(8mm)}
      ctr([PASCASARJANA#linebreak()UNIVERSITAS NEGERI JAKARTA#linebreak()#year],bold:true)
    }
    next()
  }
  cover()
  if ug{cover(en:true)}else{counter(page).update(1);cover(inner:true)}
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c)={show heading:set align(center);heading(level:1,numbering:none,outlined:true,c)}
  let fields(..kv)=compact(grid(columns:(43mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let sig(role,n,i:"")=compact({ctr(role);v(18mm);ctr(if has(n){n}else{line(length:43mm)});if has(i){ctr([NIP #i])};ctr([Tanggal: #g("approval_date")])})
  let mysign()=align(right,compact([#city, #g("approval_date")#linebreak()Yang menyatakan,#v(24mm)#names#linebreak()#id]))
  let sigpair()=grid(columns:(1fr,1fr),column-gutter:6mm,align:top,
      sig(if level=="S3"{[Promotor]}else{[Pembimbing I]},advisors.at(0,default:""),i:advisor-ids.at(0,default:"")),
      sig(if level=="S3"{[Co-Promotor]}else{[Pembimbing II]},advisors.at(1,default:""),i:advisor-ids.at(1,default:"")))
  if named{
    if ug{
      front([LEMBAR PERSETUJUAN DOSEN PEMBIMBING])
      v(12mm)
      fields(([Nama Mahasiswa],names),([NIM],id),([Judul Penelitian],meta.title))
      v(6mm)
      compact([Naskah ini telah diperiksa oleh dosen pembimbing untuk mengikuti ujian skripsi.])
      s("advisors-approval")
      v(22mm)
      sigpair()
      next()
      front([LEMBAR PENGESAHAN])
      v(12mm)
      fields(([Nama Mahasiswa],names),([NIM],id),([Program Studi],program),([Judul Penelitian],meta.title))
      v(6mm)
      compact([Tim Penguji:])
      compact(table(columns:(32mm,1fr,28mm),stroke:.5pt,align:left+top,
        table.header([Jabatan],[Nama],[Tanda tangan]),
        ..committee.enumerate().map(((i,n))=>([Penguji #str(i+1)],n,[ ])).flatten(),
        [Pembimbing I],advisors.at(0,default:""),[ ],
        [Pembimbing II],advisors.at(1,default:""),[ ]))
      v(12mm)
      grid(columns:(1fr,1fr),column-gutter:6mm,sig([Dekan],g("dean")),sig([Koordinator Program Studi],g("program_head"),i:g("head_id")))
      s("approval")
      next()
    }else{
      front([PERSETUJUAN KOMISI PEMBIMBING])
      v(8mm)
      block(width:100%,stroke:.5pt,inset:5mm,compact({
        ctr(if level=="S3"{[DIPERSYARATKAN UNTUK UJIAN TERBUKA DISERTASI PROMOSI DOKTOR]}else{[DIPERSYARATKAN UNTUK YUDISIUM MAGISTER]},bold:true)
        v(3pt)
        line(length:100%)
        v(3pt)
        sigpair()
        v(3pt)
        line(length:100%)
        v(3pt)
        grid(columns:(1fr,1fr),column-gutter:6mm,sig([Ketua],g("dean")),sig([Koordinator Program Studi],g("program_head")))
        v(3pt)
        line(length:100%)
        v(3pt)
        fields(([Nama],names),([NIM],id),([Tanggal lulus],g("defense_date")),([Angkatan],g("cohort")))
      }))
      s("approval")
      next()
    }
    let originality()={
      front(if ug{[SURAT PERNYATAAN KEASLIAN KARYA]}else{[SURAT PERNYATAAN ORISINALITAS KARYA ILMIAH]})
      v(8mm)
      compact([Yang bertanda tangan di bawah ini:])
      fields(([Nama Lengkap],names),([NIM],id),([Tempat/Tanggal Lahir],g("date_of_birth")),([Program],qualification),([Program Studi],program))
      v(5mm)
      if has(s("originality")){s("originality")}else{
        [Dengan ini menyatakan bahwa #lower(work) dengan judul #meta.title merupakan karya saya sendiri. Semua sumber yang dikutip maupun dirujuk telah dinyatakan dengan benar.]
      }
      mysign()
      next()
    }
    let publication()={
      front(if ug{[LEMBAR PERSETUJUAN PUBLIKASI]}else{[HALAMAN PERNYATAAN COPYRIGHT TRANSFER TUGAS AKHIR UNTUK KEPENTINGAN AKADEMIS]})
      v(7mm)
      compact([Sebagai sivitas akademik Universitas Negeri Jakarta, saya yang bertanda tangan di bawah ini:])
      fields(([Nama],names),([No. Registrasi],id),([Program Studi],program),([Fakultas],if ug{[Ekonomi dan Bisnis]}else{[Pascasarjana]}),([Jenis karya],work))
      v(5mm)
      if has(s("publication-consent")){s("publication-consent")}else{[Pernyataan persetujuan publikasi diisi dan disahkan oleh penulis sesuai ketentuan Universitas Negeri Jakarta.]}
      mysign()
      next()
    }
    if ug{publication();originality()}else{originality();publication()}
    if not ug and has(s("publications")){front([PERNYATAAN PUBLIKASI]);s("publications");mysign();next()}
  if ug and has(s("publications")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[Pernyataan publikasi ini tidak disertakan dalam format S1. Pilih S2 atau S3 untuk mengekspornya pada format yang sesuai.]))}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      if ug{front(if en{[ABSTRACT]}else{[ABSTRAK]})}
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if ug{
        if named{strong([#if has(names){[#upper(names). ]}#if has(id){[#id. ]}])}
        strong(upper(if en{title-en}else{meta.title}))
        [ . #if en{[Undergraduate Thesis. #if has(program-en){[#program-en Study Program, ]}Faculty of Economics and Business, State University of Jakarta#if has(year){[, #year]}.]}else{[#work. #if has(program){[Program Studi #program, ]}Fakultas Ekonomi dan Bisnis, Universitas Negeri Jakarta#if has(year){[, #year]}.]}]
        parbreak()
      }else{
        ctr(upper(if en{title-en}else{meta.title}),bold:true)
        if named{ctr(names)}
        ctr(if en{program-en}else{program})
        front(if en{[ABSTRACT]}else{[ABSTRAK]})
      }
      a
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata kunci:]} #k.join(", ")]}
      if ug or en{next()}else{v(8mm)}
    }
  }
  summary()
  summary(en:true)
  if not ug{next()}
  if named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  if named and has(s("dedication")){front([PERSEMBAHAN]);s("dedication");next()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:if ug{spacing}else{single},spacing:if ug{spacing}else{single})
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:if ug{spacing}else{single},link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:if ug{spacing}else{single},spacing:if ug{spacing}else{single});outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if has(s("symbols")){front([DAFTAR SINGKATAN]);s("symbols");next()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:4pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:if ug{top}else{bottom},separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,text(size:if ug{11pt}else{12pt},if ug{strong(c)}else{c})))
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show table.cell:c=>block(width:100%,inset:3pt,align(if c.y==0{center+top}else{left+top},c.body))
  set math.equation(numbering:if ug{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:1):set block(above:0pt,below:if ug{2*spacing+12pt}else{spacing},sticky:true)
    show heading.where(level:1):h=>{
      next()
      metadata("chapter-start")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      if ug{counter(math.equation).update(0)}
      upper(h)
    }
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering("1.1.1",..n)}},supplement:[Bab])
    s("body")
  }
  if has(s("bibliography")){next();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:single)}
  if has(s("appendix")){
    next()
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
  if named and has(s("biography")){next();metadata("chapter-start");front([DAFTAR RIWAYAT HIDUP]);s("biography")}
}
