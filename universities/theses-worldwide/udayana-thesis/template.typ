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
  let year=g("year")
  let city=g("city",d:"Denpasar")
  let title-en=if has(g("title_en")){g("title_en")}else{meta.title}
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let ids=if named{lines(g("advisor_id"))}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=13.8pt*(if ug{2}else{1.5}) - 12pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.5mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context {
    if not page-here("unnumbered"){
      if not main(){align(center,counter(page).display("i"))}
      else if page-here("chapter-start"){align(center,counter(page).display("1"))}
    }
  }
  let header()=context {
    if main() and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  }
  set page(width:21.5cm,height:29.7cm,margin:(left:4cm,right:3cm,top:3cm,bottom:3cm),numbering:"i",header:header(),footer:footer(),header-ascent:1.5cm,footer-descent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:40mm,height:40mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(40mm)}
  }
  let institution(inner:false)=ctr([#if inner or ug{[PROGRAM STUDI #upper(program)#linebreak()]}#if ug{[FAKULTAS KEDOKTERAN]}else{[PASCASARJANA]}#linebreak()UNIVERSITAS UDAYANA#linebreak()DENPASAR#linebreak()#year],bold:true,size:14pt)
  let identity(inner:false)=if named{ctr(upper(names),bold:true);if inner{ctr([#if not ug{[NIM. ]}#id],bold:true)}}
  let cover(inner:false)={
    ctr(upper(work),bold:true,size:14pt)
    v(14mm)
    ctr(upper(meta.title),bold:true,size:16pt)
    v(1fr)
    logo()
    v(8mm)
    identity(inner:inner)
    v(1fr)
    institution(inner:inner)
  }
  metadata("unnumbered")
  cover()
  next()
  counter(page).update(1)
  if ug{{show heading:_=>[];heading(level:1,numbering:none,outlined:true)[SAMPUL DALAM]}}
  cover(inner:true)
  next()
  if not ug{
    ctr(upper(meta.title),bold:true,size:12pt)
    v(1fr)
    ctr([#work untuk Memperoleh Gelar #qualification#linebreak()pada Program Studi #qualification #program,#linebreak()Pascasarjana Universitas Udayana])
    v(1fr)
    identity(inner:true)
    v(1fr)
    institution(inner:true)
    next()
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let fields(..kv)=compact(grid(columns:(30mm,3mm,1fr),align:left+top,row-gutter:5pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let sig(role,n,i:"")=compact({
    role
    v(24mm)
    if has(n){n}else{line(length:45mm)}
    linebreak()
    [NIP. #i]
  })
  let sup(i,role)=sig(role,advisors.at(i,default:""),i:ids.at(i,default:""))
  if named{
    if ug{ctr(upper(meta.title),bold:true);v(10mm)}
    front([Lembar Pengesahan])
    v(10mm)
    ctr([#upper(work) INI TELAH DISETUJUI#linebreak()TANGGAL #g("approval_date")],bold:ug)
    v(12mm)
    if level=="S3"{
      align(center,sup(0,[Promotor,]))
      v(7mm)
      grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sup(1,[Kopromotor I,]),sup(2,[Kopromotor II,]))
    }else{
      grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sup(0,[Pembimbing I,]),sup(1,[Pembimbing II,]))
    }
    v(12mm)
    ctr([Mengetahui,])
    if ug{align(center,sig([Ketua Program Studi Sarjana Kedokteran dan Profesi Dokter#linebreak()Fakultas Kedokteran Universitas Udayana,],g("program_head"),i:g("head_id")))}
    else{grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,sig([Direktur#linebreak()Pascasarjana#linebreak()Universitas Udayana,],g("dean"),i:g("dean_id")),sig([Koordinator Program Studi #program#linebreak()Pascasarjana#linebreak()Universitas Udayana,],g("program_head"),i:g("head_id")))}
    s("approval")
    next()
    if has(g("defense_date")) or committee.len()>0 or has(s("examination")){
      {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN PENETAPAN TIM PENGUJI]}
      ctr([#work ini Telah Diuji#if level=="S3"{[ pada Ujian Tertutup]}#linebreak()Tanggal: #g("defense_date")])
      v(16mm)
      ctr([Tim Penguji #work Berdasarkan Surat Tugas #if ug{[Ketua Program Studi]}else{[Direktur Pascasarjana]} Universitas Udayana, No.: #g("order_number"), Tanggal #g("order_date")])
      v(20mm)
      fields(([Ketua],g("examiner_head")),([Anggota],compact({for (i,n) in committee.enumerate(){[#str(i+1). #n];parbreak()}})))
      s("examination")
      next()
    }
    if has(s("originality")){front([SURAT PERNYATAAN]);s("originality");next()}
    if has(s("acknowledgements")){front(if ug{[KATA PENGANTAR]}else{[UCAPAN TERIMA KASIH]});s("acknowledgements");next()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      ctr(upper(if en{title-en}else{meta.title}),bold:true)
      set par(leading:single,spacing:single,first-line-indent:(amount:12.5mm,all:true),justify:true)
      if en and not ug{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en and not ug{emph([Key words:])}else if en{[Keywords:]}else{[Kata kunci:]} #k.join(", ")]}
      next()
    }
  }
  summary()
  summary(en:true)
  if has(s("summary")){front([RINGKASAN]);set par(leading:single,spacing:single);s("summary");next()}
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
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:if ug{single}else{spacing});align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=if not ug and x.func()==figure{{let chap=counter(heading).at(x.location()).first();let app=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=x.location().page());[#if app{numbering("A",chap)}else{str(chap)}.#x.caption.counter.at(x.location()).first()]}}else{e.prefix()};block(width:100%,above:0pt,below:if ug{8.7pt}else{single},link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if has(s("symbols")){front(if ug{[DAFTAR ARTI LAMBANG, SINGKATAN, DAN ISTILAH]}else{[DAFTAR SINGKATAN DAN ISTILAH]});compact(s("symbols"));next()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:if ug{single}else{spacing})
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:if ug{linebreak()}else{[.#linebreak()]})
  show figure.where(kind:table):set figure.caption(position:top,separator:if ug{linebreak()}else{[.#linebreak()]})
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,if ug{strong(c)}else{c}))
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show table.cell:c=>block(width:100%,inset:3pt,align(if c.y==0{center+top}else{left+top},c.body))
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption!=none and hd!=none and hd.func()==table.header{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=145mm
      let tw=if equal{available}else{measure(t,width:available).width}
      set table(stroke:(x,y)=>(top:none,bottom:if y==0{.5pt}else{none}))
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued and ug{
          let num=f.caption.counter.at(f.location()).first()
          let chap=counter(heading).at(f.location()).first()
          let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
          let prefix=if appendix{numbering("A",chap)}else{str(chap)}
          block(width:tw,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(center,compact([Tabel #prefix.#num#linebreak()#f.caption.body (lanjutan)])))
        }else{[]}
        let gap=if continued{measure(cap,width:tw).height}else{0pt}
        block(width:if equal{tw*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued and ug{place(top+left,cap)}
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
    show heading.where(level:1):set text(size:if ug{14pt}else{12pt})
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
    show heading.where(level:1):h=>{
      next()
      metadata("chapter-start")
      if not ug{v(10mm,weak:false)}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      upper(h)
    }
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering("1.1",..n)}},supplement:[Bab])
    s("body")
  }
  if has(s("bibliography")){next();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:if ug{8.7pt}else{single})}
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
}
