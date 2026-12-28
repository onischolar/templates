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
  let city=g("city",d:"Jakarta")
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let duplex=ug
  let spacing=if phd{15.6pt}else{8.7pt}
  let single=1.8pt
  // The official chapter number is styled and followed by a line break.
  // For a chapter reference, use the target chapter's native counter inline.
  show ref.where(supplement:auto,form:"normal"): it=>context {
    let e=it.element
    if e!=none and e.func()==heading and e.level==1 and e.supplement==[Bab] and e.numbering!=none {
      let n=counter(heading).at(e.location()).first()
      link(it.target,[BAB #numbering(if ug{"1"}else{"I"},n)])
    }else{it}
  }
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.5mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context {
    let chapter-blank=main() and not page-here("chapter-start") and query(metadata.where(value:"chapter-gap")).any(m=>m.location().page()+1==here().page()) and query(metadata.where(value:"chapter-start")).any(m=>m.location().page()==here().page()+1)
    let front-blank=not main() and query(metadata.where(value:"front-gap")).any(m=>m.location().page()==here().page()) and query(metadata.where(value:"main-start")).any(m=>m.location().page()==here().page()+1)
    let blank=duplex and (chapter-blank or front-blank)
    if not blank and not page-here("unnumbered"){
      if not main(){align(if level=="S2"{right}else{center},move(dy:if ug{-12pt}else{0pt},counter(page).display("i")))}
      else if level=="S2"{align(right,counter(page).display("1"))}
      else if page-here("chapter-start"){align(center,move(dy:if ug{16.35pt}else{0pt},counter(page).display("1")))}
    }
  }
  let header()=context {
    let blank=duplex and not page-here("chapter-start") and query(metadata.where(value:"chapter-gap")).any(m=>m.location().page()+1==here().page()) and query(metadata.where(value:"chapter-start")).any(m=>m.location().page()==here().page()+1)
    if main() and not blank and not page-here("chapter-start") and not page-here("unnumbered") and level!="S2"{
      align(if ug and not calc.odd(counter(page).get().first()){left}else{right},counter(page).display("1"))
    }
  }
  set page(paper:"a4",margin:if ug{(left:4cm,right:2.5cm,top:2.5cm,bottom:2.5cm)}else if phd{(left:4cm,right:3cm,top:4cm,bottom:3cm)}else{(inside:4cm,outside:3cm,top:3cm,bottom:3cm)},numbering:"i",header:header(),footer:footer(),footer-descent:if ug{0pt}else{1.5cm},header-ascent:1cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()={
    let h=if ug or phd{30mm}else{50mm}
    let w=if phd{65mm}else{50mm}
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:w,height:h,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(h)}
  }
  let faculty=g("faculty_type",d:"BGP")
  let school=if ug{"BINUS Business School Undergraduate Program"}else if phd{"BINUS GRADUATE PROGRAM"}else if faculty=="SOA"{"SCHOOL OF ACCOUNTING"}else{"BINUS GRADUATE PROGRAM"}
  let ids=lines(id)
  let title-en=g("title_en")
  let author-rows()=if named and has(names){
    if ug{
      align(center,grid(columns:(auto,auto),align:(left+top,left+top),column-gutter:4mm,row-gutter:spacing,..meta.authors.enumerate().map(((i,a))=>(a.name,ids.at(i,default:""))).flatten()))
    }else{ctr([#names#linebreak()#id],bold:true)}
  }
  let institution()=if ug{ctr([Management Program#linebreak()Management Study Program#linebreak()#school#linebreak()Universitas Bina Nusantara#linebreak()Jakarta#linebreak()#year],bold:true)}
    else if phd{ctr([DOCTOR OF COMPUTER SCIENCE#linebreak()BINUS GRADUATE PROGRAM#linebreak()BINUS UNIVERSITY#linebreak()#year],bold:true,size:14pt)}
    else{ctr([#upper(program)#linebreak()#school#linebreak()UNIVERSITAS BINA NUSANTARA#linebreak()JAKARTA#linebreak()#year],bold:true)}
  let requirement()=ctr([Diajukan sebagai salah satu syarat untuk memperoleh gelar#linebreak()#degree#if ug{[ #linebreak()Program Studi Manajemen#linebreak()Jenjang Pendidikan Strata-1]}else{[ #linebreak()pada]}])
  let cover(inner:false)={
    if ug{v(40pt)}
    ctr(upper(meta.title),bold:true,size:if phd or level=="S2"{14pt}else{12pt})
    if phd and has(title-en){ctr(emph(upper(title-en)),bold:true,size:14pt)}
    v(1fr)
    if ug{ctr([SKRIPSI],bold:true);v(1fr);if inner{requirement()};ctr([Oleh]);author-rows()}
    else if phd{if inner and advisors.len()>0{ctr([TIM PROMOTOR],bold:true,size:14pt);ctr(advisors.join("\n"));v(1fr)};author-rows();v(6mm);ctr([DISERTASI],bold:true,size:14pt)}
    else{author-rows()}
    v(1fr)
    logo()
    v(1fr)
    if inner and level=="S2"{requirement();v(1fr)}
    institution()
    if ug{v(1fr)}
  }
  metadata("unnumbered")
  cover()
  next()
  counter(page).update(1)
  if level!="S2"{metadata("unnumbered")}
  {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN JUDUL]}
  cover(inner:true)
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:if phd{spacing+27.6pt}else{spacing},below:spacing,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let sig(role,n)=compact({ctr(role);v(20mm);ctr(if has(n){[(#n)]}else{line(length:45mm)})})
  let fields(..kv)=compact(grid(columns:(39mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let codes=lines(g("advisor_id"))
  let supervisor(role,i)=compact({ctr(role);v(16mm);ctr(advisors.at(i,default:""));ctr(codes.at(i,default:""))})
  let signatures()=if phd{
    supervisor([Promotor],0)
    grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,supervisor([Ko-Promotor 1],1),supervisor([Ko-Promotor 2],2))
  }else if advisors.len()>1{grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,supervisor([Pembimbing 1],0),supervisor([Pembimbing 2],1))}
  else{supervisor([Pembimbing],0)}
  let approval()={
    if phd{metadata("unnumbered");{show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN PENGESAHAN]};ctr(upper(meta.title),bold:true,size:14pt);if has(title-en){ctr(emph(upper(title-en)),bold:true,size:14pt)};author-rows();ctr([DISERTASI],bold:true);ctr([Telah disetujui oleh Tim Promotor pada tanggal #g("approval_date")]);v(10mm);signatures();sig([Head of Doctor of Computer Science,],g("program_head"))}
    else if ug{front([HALAMAN PERSETUJUAN DOSEN PEMBIMBING]);ctr(upper(meta.title),bold:true);ctr([SKRIPSI],bold:true);v(12mm);ctr([Disusun oleh:]);author-rows();v(10mm);ctr([Disetujui oleh:]);ctr([Pembimbing dan Head of Study Program]);signatures();sig([Head of Management Study Program],g("program_head"));ctr([Universitas Bina Nusantara#linebreak()#year])}
    else{{show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN PENGESAHAN]};fields(([Judul Tesis],meta.title),([Nama Mahasiswa],names),([NIM],id));v(12mm);logo();v(1fr);ctr([Dibimbing oleh:]);signatures();v(1fr)}
    s("approval")
    next()
  }
  let originality()={
    if ug{ctr([Universitas Bina Nusantara],bold:true);line(length:100%);front([Pernyataan Kesiapan Skripsi untuk Sidang Skripsi]);author-rows();[dengan ini menyatakan bahwa Skripsi yang berjudul:];ctr(upper(meta.title),bold:true);if has(title-en){ctr(emph(upper(title-en)),bold:true)}}
    else{front([HALAMAN PERNYATAAN]);if phd{ctr(upper(meta.title),bold:true)}}
    if has(s("originality")){s("originality")}else{[Saya, #names, #id, menyatakan bahwa karya ini merupakan hasil penelitian saya sendiri dengan bimbingan dosen pembimbing. Sumber kutipan telah saya cantumkan dalam daftar pustaka.];if not ug and not phd{[I, #names, #id, acknowledge that this thesis is my own research with guidance from my supervisor, and that all sources are acknowledged.]}}
    v(10mm)
    if ug{
      align(right,compact([#city, #g("approval_date")]))
      grid(columns:((1fr,)*calc.max(1,calc.min(3,meta.authors.len()))),align:center+top,column-gutter:4mm,row-gutter:8mm,..meta.authors.enumerate().map(((i,a))=>compact({v(16mm);ctr(a.name);ctr(ids.at(i,default:""))})))
      ctr([Disetujui oleh Pembimbing])
      signatures()
    }else{align(right,compact([#city, #g("approval_date")#v(18mm)#names#linebreak()#id]))}
    next()
  }
  if named{
    if phd and (has(s("approval")) or advisors.len()>0){approval()}
    if has(s("originality")) or has(id){originality()}
    if not phd and (has(s("approval")) or advisors.len()>0){approval()}
    if has(s("examination")){front([HALAMAN PERNYATAAN DEWAN PENGUJI]);s("examination");next()}
    if has(s("copyright")){
      let people=if ug and meta.authors.len()>0{meta.authors}else{((name:names),)}
      for (i,a) in people.enumerate(){
        front([PERNYATAAN])
        if level=="S2"{ctr([STATEMENT],bold:true)}
        fields(([Nama],a.name),([NIM],ids.at(i,default:"")),([Judul],meta.title))
        s("copyright")
        align(right,compact([#city, #g("approval_date")#v(18mm)#a.name]))
        next()
      }
    }
    if has(s("dedication")) and not ug{front([MOTTO]);v(1fr);align(center,s("dedication"));v(1fr);next()}
    if not ug and has(s("acknowledgements")){front(if phd{[KATA PENGANTAR]}else{[PRAKATA]});s("acknowledgements");next()}
  }
  let summary(en:false,break-page:true)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      {show heading:set text(style:if en or ug{"italic"}else{"normal"});front(if en{[ABSTRACT]}else{[ABSTRAK]})}
      set par(leading:if level=="S2"{spacing}else{single},spacing:single,first-line-indent:0pt,justify:true)
      if phd{v(27.6pt)}
      if en{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.join(", ")]}
      if break-page{next()}
    }
  }
  if ug{
    if has(s("abstract")) or has(s("abstract-en")){
      ctr([UNIVERSITAS BINA NUSANTARA],bold:true)
      line(length:100%)
      ctr([Management Program#linebreak()Management Study Program#linebreak()#school#linebreak()Skripsi #degree#linebreak()#g("semester")])
      ctr(upper(meta.title),bold:true)
      author-rows()
      summary(en:true,break-page:false)
      summary(break-page:false)
      next()
    }
    if named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  }else{summary(en:true);summary()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:spacing,spacing:spacing)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering(if ug{"1"}else{"I"},counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:3)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=if x.func()==figure and query(figure.where(kind:x.kind,outlined:true)).len()==1{x.supplement}else{e.prefix()};block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))

  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  if duplex{metadata("front-gap");pagebreak(to:"odd",weak:true)}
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
    let pre=[#c.supplement #num#if level=="S2"{[.]}]
    let cap=if phd{[#strong(pre) #c.body]}else{[#pre #c.body]}
    block(width:100%,sticky:c.position==top,compact(if ug and measure(cap,width:145mm).height>14pt{grid(columns:(auto,1fr),align:left+top,column-gutter:3pt,pre,c.body)}else{align(center,cap)}))
  }
  show figure:set block(above:spacing+if phd{13.8pt}else if ug{6.9pt}else{0pt},below:spacing+if phd{13.8pt}else if ug{6.9pt}else{0pt})
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none or p.body.func()!=table or f.caption==none{return f}
    let t=p.body
    let children=t.children
    let hd=children.first(default:none)
    if hd==none or hd.func()!=table.header{return f}
    let n=t.columns.len()
    let equal=t.columns.all(x=>x==auto)
    let available=if ug{145mm}else{140mm}
    let opts=t.fields()
    let _=opts.remove("children")
    if equal{opts.insert("columns",(1fr,)*n)}
    opts.insert("inset",0pt)
    opts.insert("align",(_,y)=>if y<=1{center+top}else{left+top})
    opts.insert("stroke",(_,y)=>if y==1{(top:.5pt,bottom:.5pt)}else{none})
    let cap=context{
      if ug and here().page()>f.location().page(){
        let num=f.caption.counter.at(f.location()).first()
        let chap=counter(heading).at(f.location()).first()
        let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
        let prefix=if appendix{numbering("A",chap)+"."}else{str(chap)+"."}
        block(width:100%,above:0pt,below:0pt,inset:(bottom:6pt),align(center,compact([Tabel #prefix#num #f.caption.body])))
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
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:if level=="S2"{14pt}else{12pt})
    show heading.where(level:1):set par(leading:if ug{15.6pt}else{spacing})
    show heading.where(level:1):set block(above:0pt,below:spacing+if phd{27.6pt}else if ug{20.7pt}else{0pt},sticky:true)
    show heading.where(level:1):h=>upper(h)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#text(weight:if ug{"regular"}else{"bold"})[BAB #numbering(if ug{"1"}else{"I"},n.first())]#linebreak()]}else{numbering("1.1",..n)}},supplement:[Bab])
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
          if duplex{metadata("chapter-gap");pagebreak(to:"odd",weak:true)}
          else{next()}
        }
        metadata("chapter-start")
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        lead.join()
        entry
      }
      payload.join()
    }
  }
  if has(s("bibliography")){next();metadata("chapter-start");front(if ug{[REFERENSI]}else{[DAFTAR PUSTAKA]});render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:spacing)}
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
    show heading.where(level:1):h=>{next();metadata("chapter-start");set align(center);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  if named and has(s("biography")){next();metadata("chapter-start");front(if ug{[RIWAYAT HIDUP]}else{[DAFTAR RIWAYAT HIDUP]});s("biography")}
}
