#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let level=g("degree_type",d:"S2")
  let work=if level=="S3"{"Disertasi"}else if level=="S2"{"Tesis"}else{"Skripsi"}
  let qualification=if level=="S3"{"Doktor"}else if level=="S2"{"Magister"}else{"Sarjana"}
  let ug=level=="S1"
  let phd=level=="S3"
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let year=g("year")
  let city=g("city",d:"Surakarta")
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=8.7pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.5mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context{
    if not page-here("unnumbered"){
      if not main(){align(center,counter(page).display("i"))}
      else if level=="S2" or page-here("chapter-start"){align(center,counter(page).display("1"))}
    }
  }
  let header()=context if main() and level!="S2" and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  set page(paper:"a4",margin:if level=="S2"{(left:4cm,right:3cm,top:3cm,bottom:2.5cm)}else{(left:4cm,right:3cm,top:4cm,bottom:3cm)},numbering:"i",header:header(),footer:footer(),footer-descent:if level=="S2"{1cm}else{1.5cm},header-ascent:2.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let title-en=g("title_en")
  let logo()={
    let w=if level=="S2"{40mm}else{45mm}
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:w,height:w,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(w)}
  }
  let faculty=if level=="S2"{"SEKOLAH PASCASARJANA"}else{"FAKULTAS KEGURUAN DAN ILMU PENDIDIKAN"}
  let program-name=if has(program){program}else if ug{"Pendidikan Pancasila dan Kewarganegaraan"}else if phd{"Doktor Pendidikan"}else{"Magister Pendidikan Dasar"}
  let month=g("month")
  let institution()=ctr([#upper(program-name)#linebreak()#faculty#linebreak()UNIVERSITAS MUHAMMADIYAH SURAKARTA#linebreak()#if level!="S2"{[#upper(month) ]}#year],bold:level=="S2",size:if level=="S2"{14pt}else{12pt})
  let identity()=if named and has(names){ctr(if level=="S2"{[Oleh]}else{[Diajukan Oleh:]});ctr([#names#if has(id){[#linebreak()#if level=="S2"{[NIM. ]}#id]}],bold:true)}
  let requirement()=if level=="S2"{ctr([Diajukan Kepada#linebreak()Program Studi #program-name#linebreak()Sekolah Pascasarjana Universitas Muhammadiyah Surakarta#linebreak()untuk Memenuhi Salah Satu Syarat Guna Memperoleh#linebreak()Gelar #degree],bold:true)}
    else{ctr([#work Diajukan untuk Memperoleh Gelar #degree#linebreak()pada Program Studi #program-name])}
  let title-block()=ctr(upper(meta.title),bold:true,size:if level=="S2"{16pt}else{12pt})
  let cover()={
    title-block()
    v(1fr)
    if level=="S2"{ctr([TESIS],bold:true,size:14pt);v(6mm);requirement();v(1fr);logo()}
    else{logo();v(1fr);requirement()}
    v(1fr)
    identity()
    v(1fr)
    institution()
  }
  metadata("unnumbered")
  cover()
  next()
  counter(page).update(1)
  {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN JUDUL]}
  cover()
  next()
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading.where(level:1):set block(above:spacing,below:spacing,sticky:true)
  show heading.where(level:2):set block(above:if level=="S2"{6pt}else{spacing},below:spacing,sticky:true)
  show heading.where(level:3):set block(above:spacing,below:spacing,sticky:true)
  show heading.where(level:2):set par(hanging-indent:7mm)
  show heading.where(level:3):set par(hanging-indent:7mm)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let sig(role,n)=compact({ctr(role);v(20mm);ctr(if has(n){[(#n)]}else{line(length:45mm)})})
  let fields(..kv)=compact(grid(columns:(39mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let advisor-ids=lines(g("advisor_id"))
  let examiners=if named{lines(g("committee"))}else{()}
  let concentration=g("concentration")
  let sg(role,n,code:"")=compact({ctr(role);v(12mm);ctr(n);if has(code){ctr([NIP/NIK/NIDN: #code])}})
  let signers()=if advisors.len()>0{for (i,n) in advisors.enumerate(){sg(if phd{[Promotor #(i+1)]}else{[Pembimbing #(i+1)]},n,code:advisor-ids.at(i,default:""))}}
  let approval(exam:false)={
    if level=="S2" and not exam{
      let count=calc.max(1,advisors.len())
      for i in range(count){
        front([NOTA PEMBIMBING])
        compact([#advisors.at(i,default:"")#linebreak()Program Studi #program-name#linebreak()Sekolah Pascasarjana#linebreak()Universitas Muhammadiyah Surakarta])
        parbreak()
        compact([Nota Dinas#linebreak()Hal: Tesis Saudara/i #names])
        parbreak()
        compact([Kepada Yth.#linebreak()Ketua Program Studi #program-name#linebreak()Sekolah Pascasarjana#linebreak()Universitas Muhammadiyah Surakarta])
        parbreak()
        [Setelah membaca, meneliti, mengoreksi, dan mengadakan perbaikan terhadap tesis saudara/i:]
        parbreak()
        fields(([Nama],names),([NIM],id),([Konsentrasi],concentration),([Judul],meta.title))
        [Dengan ini kami menilai tesis telah memenuhi persyaratan untuk diajukan pada ujian tesis.]
        if i==0{parbreak();s("approval")}
        align(right,compact([#city, #g("approval_date")#linebreak()Pembimbing #(i+1)#v(15mm)#advisors.at(i,default:"")]))
        next()
      }
    }else if exam{
      front([HALAMAN PENGESAHAN])
      if phd{ctr([DISERTASI],bold:true)}
      title-block()
      v(6mm)
      ctr([Yang dipersiapkan dan disusun oleh:])
      ctr([#names#linebreak()#id],bold:true)
      v(4mm)
      ctr([Telah dipertahankan di depan Dewan Penguji#linebreak()pada #g("approval_date")#linebreak()dan dinyatakan telah memenuhi syarat])
      if examiners.len()>0{
        compact([Susunan Dewan Penguji:])
        grid(columns:(1fr,auto),align:left+top,column-gutter:5mm,row-gutter:6pt,..examiners.enumerate().map(((i,n))=>([#(i+1). #n],[(................)])).flatten())
      }
      s("examination")
      sg(if level=="S2"{[Direktur Pascasarjana]}else{[Dekan Fakultas Keguruan dan Ilmu Pendidikan]},g("program_head"))
      next()
    }else{
      {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN PERSETUJUAN]}
      title-block()
      v(9mm)
      identity()
      v(8mm)
      ctr([#work ini telah disetujui oleh pembimbing Fakultas Keguruan dan Ilmu Pendidikan, Universitas Muhammadiyah Surakarta untuk dipertahankan di hadapan tim penguji.])
      ctr([#city, #g("approval_date")])
      signers()
      s("approval")
      next()
    }
  }
  let original()={
    front(if level=="S2"{[PERNYATAAN KEASLIAN TESIS]}else if ug{[PERNYATAAN ORISINALITAS]}else{[PERNYATAAN]})
    [Saya yang bertanda tangan di bawah ini,]
    fields(([Nama],names),([NIM],id),([Program Studi],program-name),([Judul #work],meta.title))
    if has(s("originality")){s("originality")}else{[Menyatakan bahwa #lower(work) ini merupakan hasil karya saya sendiri dan bebas plagiarisme, kecuali yang dikutip dengan sumber yang tercantum dalam daftar pustaka.]}
    v(10mm)
    align(right,compact([#city, #g("approval_date")#linebreak()Yang membuat pernyataan,#v(15mm)Materai#v(5mm)#names#linebreak()#id]))
    next()
  }
  if named{
    if level!="S2" and (has(s("originality")) or has(id)){original()}
    if advisors.len()>0 or has(s("approval")){approval()}
    if examiners.len()>0 or has(s("examination")){approval(exam:true)}
    if level=="S2" and (has(s("originality")) or has(id)){original()}
    if level=="S2" and (has(s("motto")) or has(s("dedication"))) {block(width:100%,above:6pt,below:6pt,[Halaman motto dan persembahan tersedia untuk skripsi S1 atau disertasi S3. Pilih jenjang tersebut.])}
    if has(s("motto")) and level!="S2"{front([Halaman Motto]);v(12mm);align(center,emph(s("motto")));next()}
    if has(s("dedication")) and level!="S2"{front([Halaman Persembahan]);v(12mm);align(center,emph(s("dedication")));next()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if level=="S2"{if en{[ABSTRACT]}else{[ABSTRAK]}}else if en{[SUMMARY]}else{[RINGKASAN]})
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if named and has(names){[#names#if has(id){[/#id]}. #strong(upper(if en and has(title-en){title-en}else{meta.title})). #if level=="S2"{if en{[Thesis. Graduate School]}else{[Tesis. Sekolah Pascasarjana]}}else if en{[Research Paper. Faculty of Teacher Training and Education]}else{[#work. Fakultas Keguruan dan Ilmu Pendidikan]}, Universitas Muhammadiyah Surakarta. #month #year.]}
      else{strong(upper(if en and has(title-en){title-en}else{meta.title}))}
      parbreak()
      a
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.sorted().join(", ")]}
      next()
    }
  }
  summary()
  summary(en:true)
  if named and has(s("acknowledgements")){front(if level=="S2"{[KATA PENGANTAR]}else{[PENGANTAR]});s("acknowledgements");align(right,[Penulis]);next()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:spacing,spacing:spacing)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:3)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=e.prefix();block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if level=="S2" and has(s("symbols")){front([DAFTAR LAMBANG]);compact(s("symbols"));next()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))

  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:spacing)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let cap=[#c.supplement #num #c.body]
    block(width:100%,sticky:c.position==top,align(center,compact(cap)))
  }
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none or p.body.func()!=table or f.caption==none{return f}
    let t=p.body
    let children=t.children
    let hd=children.first(default:none)
    if hd==none or hd.func()!=table.header{return f}
    let n=t.columns.len()
    let equal=t.columns.all(x=>x==auto)
    let available=140mm
    let opts=t.fields()
    let _=opts.remove("children")
    if equal{opts.insert("columns",(1fr,)*n)}
    opts.insert("inset",0pt)
    opts.insert("align",(_,y)=>if y<=1{center+top}else{left+top})
    opts.insert("stroke",(_,y)=>if y==1{(top:.5pt,bottom:.5pt)}else{none})
    let cap=context{
      if here().page()>f.location().page(){
        let num=f.caption.counter.at(f.location()).first()
        let chap=counter(heading).at(f.location()).first()
        let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
        let prefix=if appendix{numbering("A",chap)+"."}else{str(chap)+"."}
        block(width:100%,above:0pt,below:0pt,inset:(bottom:6pt),align(center,compact([Tabel #prefix#num (lanjutan)])))
      }
    }
    let new-header=table.header(table.cell(colspan:n,inset:0pt,stroke:none,cap),..hd.children)
    let rest=children.slice(1)
    let closing=block(height:4pt)
    let rows=if children.any(c=>c.func()==table.footer){rest}else{rest+(table.footer(repeat:false,table.cell(colspan:n,inset:0pt,stroke:(top:.5pt),closing)),)}
    show table.cell:c=>if c.y==0 or c.body==closing{c.body}else{block(width:100%,inset:2pt,align(if c.y==1{center+top}else{left+top},c.body))}
    block(width:100%,breakable:true,[
      #if p.above{p.captions;v(f.gap,weak:true)}
      #align(center,table(..opts,new-header,..rows))
      #if not p.above{v(f.gap,weak:true);p.captions}
      #if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
      #p.footnotes
    ])
  }
  set math.equation(numbering:n=>[(#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:12pt)
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
    show heading.where(level:1):h=>upper(h)
    show heading.where(level:2):set text(style:if level=="S2"{"normal"}else{"italic"})
    show heading.where(level:4):set heading(supplement:[Subbab])
    show heading.where(level:5):set heading(supplement:[Subbab])
    show heading.where(level:4):it=>if level=="S2"{it}else{[#emph([#context numbering(it.numbering,..counter(heading).at(it.location())) #it.body.])#h(.35em)]}
    show heading.where(level:5):it=>if level=="S2"{it}else{[#emph([#context numbering(it.numbering,..counter(heading).at(it.location())) #it.body.])#h(.35em)]}
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering(("I","A.","1.","a.","1)","a)","(1)","(a)").at(calc.min(n.len()-1,7)),n.last())}},supplement:[Bab])
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let parts(content)={
      let nodes=if content.has("children"){content.children}else{(content,)}
      let groups=()
      let h=none
      let lead=()
      let payload=()
      let blank(n)=n in ([],[ ]) or n.func()==parbreak
      let positional=(context []).func()
      for e in nodes{
        if top(e){
          let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
          let marker=if k!=none and k.last().func()==positional{payload.slice(k.first())}else{()}
          if marker.len()>0{payload=payload.slice(0,k.first())}
          if h!=none or payload.any(x=>not blank(x)){groups.push((h,lead,payload));payload=()}
          else{payload=()}
          h=e
          lead=marker
        }else{payload.push(e)}
      }
      if h!=none or payload.len()>0{groups.push((h,lead,payload))}
      groups
    }
    for (i,(entry,lead,payload)) in parts(s("body")).enumerate(){
      if entry!=none{
        if i>0{
          next()
        }
        metadata("chapter-start")
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        if level=="S2"{counter(footnote).update(0)}
        lead.join()
        entry
      }
      if level=="S2"{payload.join()}else{oni-run-in-headings(payload.join(),levels:(4,5))}
    }
  }
  if has(s("bibliography")){next();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:spacing)}
  if has(s("appendix")){
    next()
    metadata("appendix-start")

    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{next();metadata("chapter-start");set align(center);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
}
