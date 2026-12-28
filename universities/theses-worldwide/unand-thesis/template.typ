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
  let city=g("city",d:"Padang")
  let title-en=if has(g("title_en")){g("title_en")}else{meta.title}
  let degree=if has(g("degree_name")){g("degree_name")}else{if ug{"Sarjana Pertanian"}else{qualification}}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let advisor-ids=if named{lines(g("advisor_id"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=8.7pt
  let single=1.8pt
  let pt()=n=>str(n)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.7mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context {
    if ug and not main() and not page-here("unnumbered"){align(right,counter(page).display("i"))}
  }
  let header()=context {
    if not page-here("unnumbered") and not page-here("chapter-start"){
      if main(){align(right,str(here().page()-query(metadata.where(value:"main-start")).first().location().page()+1))}else if not ug{align(right,counter(page).display("i"))}
    }
  }
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:3cm,bottom:3cm),numbering:"i",header:header(),footer:footer(),header-ascent:if ug{1cm}else{1.5cm},footer-descent:1cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:36mm,height:43mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(43mm)}
  }
  let institution()=ctr(if ug{[FAKULTAS PERTANIAN#linebreak()UNIVERSITAS ANDALAS#linebreak()PADANG#linebreak()#year]}else{[SEKOLAH PASCASARJANA#linebreak()UNIVERSITAS ANDALAS#linebreak()#year]},bold:true)
  let identity()=if named and has(names){if ug{ctr([Oleh]);v(5mm)};ctr(if ug{upper(names)}else{names},bold:ug);ctr(if ug{[NIM. #id]}else{id},bold:ug)}
  let title-cover()=ctr(upper(meta.title),bold:ug,size:if ug{14pt}else{12pt})
  let cover()={
    metadata("unnumbered")
    title-cover()
    v(15mm)
    ctr(if ug{upper(work)}else{work},bold:ug)
    v(14mm)
    identity()
    v(1fr)
    logo()
    v(1fr)
    institution()
    next()
  }
  cover()
  if ug{counter(page).update(1)}
  cover()
  metadata("unnumbered")
  title-cover()
  v(30mm)
  identity()
  v(22mm)
  ctr(if ug{upper(work)}else{work},bold:true)
  v(10mm)
  ctr([Sebagai Salah Satu Syarat untuk Memperoleh Gelar #degree #if not ug{[pada Sekolah Pascasarjana Universitas Andalas]}],bold:true)
  v(1fr)
  institution()
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single,spacing:spacing,justify:false)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  let front(c,listed:true)={
    show heading:set align(center)
    show heading:set text(size:if ug{14pt}else{12pt})
    show heading:set block(above:0pt,below:15.6pt,sticky:true)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let fields(..kv)=compact(grid(columns:(38mm,3mm,1fr),align:left+top,row-gutter:5pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let sig(role,n,i:"")=compact({ctr(role,bold:ug);v(19mm);ctr(if has(n){n}else{line(length:45mm)},bold:ug);if has(i){ctr([NIP. #i],bold:ug)}})
  let mysign()=align(right,compact([#city, #g("approval_date")#linebreak()Penulis#v(24mm)#names#linebreak()#id]))
  let originality()={
    front(if ug{[PERNYATAAN ORISINILITAS SKRIPSI]}else{[PERNYATAAN]},listed:false)
    v(8mm)
    if has(s("originality")){s("originality")}else{[Dengan ini penulis menyatakan bahwa #lower(work) berjudul #meta.title merupakan hasil karya sendiri. Sumber kutipan dari karya orang lain telah dicantumkan sesuai kaidah ilmiah.]}
    v(8mm)
    mysign()
    next()
  }
  if named{
    if ug{originality();metadata("unnumbered");title-cover();v(8mm);identity();v(8mm);ctr([MENYETUJUI:],bold:true)}
    else{
      front([HALAMAN PERSETUJUAN],listed:false)
      fields(([Judul #work],meta.title),([Nama Mahasiswa],names),([Nomor Pokok],id),([Program Studi],program))
      v(8mm)
      [#work telah diuji dan dipertahankan di depan sidang panitia ujian akhir #degree pada Sekolah Pascasarjana Universitas Andalas, tanggal #g("defense_date").]
      ctr([Menyetujui,])
      ctr([Komisi Pembimbing])
    }
    if level=="S3"{
      sig([Ketua],advisors.at(0,default:""),i:advisor-ids.at(0,default:""))
      grid(columns:(1fr,1fr),column-gutter:8mm,sig([Anggota],advisors.at(1,default:""),i:advisor-ids.at(1,default:"")),sig([Anggota],advisors.at(2,default:""),i:advisor-ids.at(2,default:"")))
    }else{
      grid(columns:(1fr,1fr),column-gutter:8mm,sig(if ug{[Dosen Pembimbing I]}else{[Ketua]},advisors.at(0,default:""),i:advisor-ids.at(0,default:"")),sig(if ug{[Dosen Pembimbing II]}else{[Anggota]},advisors.at(1,default:""),i:advisor-ids.at(1,default:"")))
    }
    v(12mm)
    grid(columns:(1fr,1fr),column-gutter:8mm,sig(if ug{[Dekan Fakultas Pertanian]}else{[Koordinator Program Studi]},if ug{g("dean")}else{g("program_head")},i:if ug{g("head_id")}else{""}),sig(if ug{[Koordinator Program Studi]}else{[Direktur Sekolah Pascasarjana]},if ug{g("program_head")}else{g("dean")}))
    if ug{v(6mm);compact([Tanggal disahkan: #g("approval_date")])}
    s("approval")
    next()
    if not ug and has(s("examination")) {block(width:100%,above:6pt,below:6pt,[Lembar pemeriksaan yang diisi ini khusus skripsi S1. Untuk tesis atau disertasi gunakan lembar persetujuan.])}
    if ug{
      [Skripsi ini telah diuji dan dipertahankan di depan Sidang Panitia Ujian Sarjana Fakultas Pertanian Universitas Andalas, pada tanggal #g("defense_date").]
      v(12mm)
      compact(table(columns:(12mm,1fr,27mm,27mm),stroke:none,align:left+horizon,inset:(y:10mm,x:2pt),
        table.header([No.],[NAMA],[TANDA TANGAN],[JABATAN]),
        ..committee.enumerate().map(((i,n))=>(str(i+1),n,[ ],if i==0{[Ketua]}else if i==1{[Sekretaris]}else{[Anggota]})).flatten()))
      s("examination")
      next()
    }
    if has(s("dedication")){compact(s("dedication"));next()}
    if has(s("biography")){front(if ug{[BIODATA]}else{[RIWAYAT HIDUP]},listed:false);compact(s("biography"));next()}
    if not ug{originality()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      ctr(upper(if en{title-en}else{meta.title}),bold:true,size:if ug{14pt}else{12pt})
      if named and not ug and has(names){
        v(4mm)
        ctr([#if en{[by]}else{[Oleh]}: #names#if has(id){[ (#id)]}])
        if advisors.len()>0{ctr([(#if en{[Supervised by]}else{[Dibawah bimbingan]}: #advisors.join(", "))])}
      }
      v(8mm)
      front(if en{[Abstract]}else{[Abstrak]})
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if en and not ug{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata kunci:]} #k.join(", ")]}
      next()
    }
  }
  if not ug{summary();summary(en:true)}
  if named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:single,spacing:single)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()). ]}else{[#e.prefix() ]}
        let first-child=e.level==2 and counter(heading).at(x.location()).last()==1
        block(width:100%,above:if ug{spacing}else if first-child{3.7pt}else{spacing},below:0pt,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:2)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:if ug{single}else{spacing});align(right,[Halaman]);outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  if has(s("symbols")){front([DAFTAR ISTILAH DAN SINGKATAN]);s("symbols");next()}
  if ug{summary();summary(en:true)}
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  counter(heading).update(0)
  set figure(numbering:"1",gap:8.7pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    if c.numbering==none{block(width:100%,sticky:c.position==top,align(left,c))}
    else{
      let prefix=[#c.supplement #numbering(c.numbering,..c.counter.get()).#h(4pt)]
      block(width:100%,sticky:c.position==top,grid(columns:(auto,1fr),align:left+top,prefix,c.body))
    }
  }
  show figure:set block(above:15.6pt,below:15.6pt)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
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
          let prefix=if appendix{[#numbering("A",chap).#num]}else{str(num)}
          block(width:tw,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(left,compact([Tabel #prefix. (Lanjutan)])))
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
  set math.equation(numbering:"(1)",supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:if ug{14pt}else{12pt})
    show heading.where(level:1):set block(above:0pt,below:29.4pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      metadata("chapter-start")
      upper(h)
    }
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first()). ]}else{numbering(("A.","1.","a.",if ug{"i."}else{"1)" }).at(calc.min(n.len()-2,3)),n.last())}},supplement:[Bab])
    s("body")
  }
  if has(s("bibliography")){next();front(if ug{[DAFTAR PUSTAKA]}else{[DAFTAR KEPUSTAKAAN]});render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:spacing)}
  if has(s("appendix")){
    next()
    metadata("unnumbered")
    align(horizon+center,text(size:14pt,weight:"bold",[LAMPIRAN]))
    next()
    metadata("appendix-start")
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{next();counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }

}
