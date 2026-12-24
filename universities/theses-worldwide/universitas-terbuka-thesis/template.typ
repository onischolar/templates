#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let level=g("degree_type",d:"S2")
  let work=if level=="S3"{"Disertasi"}else if level=="S2"{"Tesis"}else{"Skripsi"}
  let qualification=if level=="S3"{"Doktor"}else if level=="S2"{"Magister"}else{"Sarjana"}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let ug=level=="S1"
  let masters=level=="S2"
  let acronym=if ug{"TAPS"}else if masters{"TAPM"}else{"TAPD"}
  let year=g("year")
  let city=g("city",d:"Tangerang Selatan")
  let title-en=if has(g("title_en")){g("title_en")}else{meta.title}
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let ids=if named{lines(g("advisor_id"))}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=13.8pt*(if masters{2}else{1.5}) - 12pt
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
      
    }
  }
  let header()=context {
    if main(){align(right,counter(page).display("1"))}
  }
  set page(paper:"a4",margin:if masters{(left:4cm,right:3cm,top:3cm,bottom:3cm)}else{25.4mm},numbering:"i",header:header(),footer:footer(),header-ascent:1.5cm,footer-descent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:20mm,height:30mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(30mm)}
  }
  let ministry=g("ministry",d:"KEMENTERIAN PENDIDIKAN TINGGI, SAINS, DAN TEKNOLOGI")
  let institution()=ctr([#if masters{[SEKOLAH PASCASARJANA]}else if ug{[PROGRAM SARJANA]}else{[PROGRAM PASCASARJANA]}#linebreak()UNIVERSITAS TERBUKA#linebreak()#upper(ministry)#linebreak()#year],bold:true)
  let cover()={
    set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
    ctr([TUGAS AKHIR PROGRAM #upper(qualification)],bold:true)
    v(10mm)
    ctr(upper(meta.title),bold:true,size:14pt)
    v(13mm)
    ctr([Disusun sebagai salah satu syarat untuk memperoleh gelar #degree],bold:masters)
    v(1fr)
    logo()
    v(8mm)
    if named and has(names){if masters{ctr([Disusun Oleh:],bold:true)};ctr(names,bold:true);ctr([NIM. #id],bold:true)}
    v(1fr)
    institution()
  }
  metadata("unnumbered")
  cover()
  next()
  counter(page).update(1)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let fields(..kv)=compact(grid(columns:(39mm,3mm,1fr),align:left+top,row-gutter:4pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let sig(role,n,i:"")=compact({
    role
    v(20mm)
    if has(n){n}else{line(length:43mm)}
    linebreak()
    [NIP/NIDN #i]
  })
  let sup(i,role)=sig(role,advisors.at(i,default:""),i:ids.at(i,default:""))
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      if masters{
        ctr(upper(if en{title-en}else{meta.title}),bold:true)
        if named and has(names){ctr(names);if has(g("email")){ctr(g("email"))}}
        ctr(if en{[Graduate School]}else{[Sekolah Pascasarjana]})
        ctr([Universitas Terbuka])
      }
      set par(leading:single,spacing:single,first-line-indent:(amount:if masters{12.7mm}else{0pt},all:true),justify:true)
      if en and not masters{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#strong(if en{[Keywords:]}else{[Kata Kunci:]}) #emph(k.sorted().join(", "))]}
      next()
    }
  }
  summary(en:true)
  summary()
  if named{
    if has(s("originality")) or has(id){
      ctr([UNIVERSITAS TERBUKA#linebreak()#if ug{[PROGRAM SARJANA]}else{[SEKOLAH PASCASARJANA]}#linebreak()PROGRAM STUDI #upper(program)],bold:true)
      v(9mm)
      front(if level=="S3"{[LEMBAR PERNYATAAN]}else if masters{[LEMBAR PERNYATAAN BEBAS PLAGIASI]}else{[PERNYATAAN]})
      if has(s("originality")){s("originality")}else{[Tugas Akhir Program #qualification yang berjudul #meta.title adalah hasil karya saya sendiri dan seluruh sumber yang dikutip maupun dirujuk telah saya nyatakan dengan benar.]}
      v(15mm)
      align(center,compact([#city, #g("approval_date")#linebreak()Yang Menyatakan#v(18mm)Meterai Rp10.000,-#v(18mm)#names#linebreak()NIM #id]))
      next()
    }
    if not ug and (has(s("examination")) or has(g("defense_date"))){
      if masters{ctr([UNIVERSITAS TERBUKA#linebreak()SEKOLAH PASCASARJANA],bold:true)}
      front(if masters{[LEMBAR PENGESAHAN HASIL UJIAN SIDANG]}else{[LEMBAR PENGESAHAN]})
      if masters{
        fields(([Nama],names),([NIM],id),([Program Studi],program),([Judul TAPM],meta.title))
        v(8mm)
        compact([TAPM telah dipertahankan di hadapan Panitia Penguji Tugas Akhir Program Magister (TAPM) Sekolah Pascasarjana Universitas Terbuka pada:])
        fields(([Hari/Tanggal],g("defense_date")),([Waktu],g("defense_time")))
        if has(g("defense_result")){compact([dan telah dinyatakan #upper(g("defense_result")).])}
        v(5mm)
        ctr([PANITIA PENGUJI TAPM],bold:true)
        let roles=([Ketua Komisi Penguji],[Penguji Ahli],[Penguji I],[Penguji II])
        for (i,r) in roles.enumerate(){grid(columns:(1fr,1fr),align:left+top,compact([#r#linebreak()Nama: #committee.at(i,default:"")]),compact([Tanda tangan#v(10mm)#line(length:42mm)]));v(5mm)}
      }else{
        compact([Tugas Akhir Program Doktor (TAPD) dengan judul #meta.title oleh #names, NIM #id, telah dipertahankan di depan Tim Penguji dalam Ujian Sidang Terbuka TAPD pada #g("defense_date").])
        v(8mm)
        let all=advisors+committee
        for (i,n) in all.enumerate(){grid(columns:(1fr,1fr),align:left+top,compact([#str(i+1). #n#linebreak()#ids.at(i,default:"")]),line(length:100%));v(9mm)}
        grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sig([Sekretaris Sidang Terbuka TAPD,],g("secretary")),sig([Ketua Ujian Sidang Terbuka TAPD,],g("examiner_head")))
        grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sig([Ketua Program Studi],g("program_head"),i:g("head_id")),sig([Direktur Sekolah Pascasarjana],g("dean"),i:g("dean_id")))
      }
      s("examination")
      next()
    }
    if not ug and (has(s("approval")) or advisors.len()>0){
      front(if masters{[PERSETUJUAN TAPM PASCAUJIAN SIDANG]}else{[LEMBAR PERSETUJUAN]})
      if masters{fields(([Judul #acronym],meta.title),([Penyusun #acronym],names),([NIM],id),([Program Studi],program),([Hari/Tanggal],g("approval_date")))}
      else{compact([Tugas Akhir Program Doktor (TAPD) dengan judul #meta.title oleh #names, NIM #id, telah dipertahankan di depan Tim Penguji dalam Ujian Sidang TAPD pada #g("defense_date").])}
      v(12mm)
      if masters{ctr([Menyetujui:])}
      if masters{grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sup(1,[Pembimbing II,]),sup(0,[Pembimbing I,]))}
      else{compact([Tim Promotor:])
        for (i,n) in advisors.enumerate(){grid(columns:(1fr,1fr),align:left+top,compact([#str(i+1). #n#linebreak()#ids.at(i,default:"")]),line(length:100%));v(8mm)}}
      v(10mm)
      ctr([Mengetahui,])
      grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sig([Ketua Program Studi],g("program_head"),i:g("head_id")),sig([Direktur Sekolah Pascasarjana],g("dean"),i:g("dean_id")))
      s("approval")
      next()
    }
    if ug and has(s("approval")){front([LEMBAR PERSETUJUAN]);s("approval");next()}
    if ug and has(s("examination")){front([LEMBAR PENGESAHAN]);s("examination");next()}
    if has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
    if has(s("biography")){front([RIWAYAT HIDUP]);s("biography");next()}
  }
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:single,spacing:single)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:if e.level==1{if ug{15.6pt}else{single}}else{if ug{8.7pt}else{single}},link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:3)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:if ug{single}else{spacing});align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=e.prefix();block(width:100%,above:0pt,below:if ug{8.7pt}else{single},link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:if ug{single}else{spacing})
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure:set figure.caption(position:top,separator:linebreak())
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    if c.numbering==none{c.body}else{strong([#c.supplement #numbering(c.numbering,..c.counter.get())]);linebreak();emph(c.body)}
  }))
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show table.cell:c=>block(width:100%,inset:2pt,align(if c.y==0{center+top}else{left+top},c.body))
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:12pt)
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
    show heading.where(level:1):h=>{
      next()
      metadata("chapter-start")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      upper(h)
    }
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering(("I","A.","1.","a.","1)").at(calc.min(n.len(),5)-1),n.last())}},supplement:[Bab])
    show heading.where(level:2):set heading(supplement:[Subbab])
    show heading.where(level:3):set heading(supplement:[Sub-subbab])
    show heading.where(level:4):set heading(supplement:[Subbab])
    show heading.where(level:5):set heading(supplement:[Subbab])
    show heading.where(level:4):it=>[#strong([#context numbering(it.numbering,..counter(heading).at(it.location())) #it.body.])#h(.35em)]
    show heading.where(level:5):it=>[#strong(emph([#context numbering(it.numbering,..counter(heading).at(it.location())) #it.body.]))#h(.35em)]
    oni-run-in-headings(s("body"))

  }
  if has(s("bibliography")){next();metadata("chapter-start");front(if masters{[DAFTAR PUSTAKA]}else{[REFERENSI]});render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:single)}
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
    show heading.where(level:1):h=>{next();metadata("chapter-start");set align(right);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  if ug and named and has(s("biography")){next();metadata("chapter-start");front([DAFTAR RIWAYAT HIDUP]);s("biography")}
}
