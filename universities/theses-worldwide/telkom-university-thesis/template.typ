#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
  let year=g("year")
  let city=g("city",d:"Bandung")
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let duplex=g("printing",d:"duplex")=="duplex"
  let spacing=8.7pt
  let single=1.8pt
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
    if blank{place(top+center,dy:-page.height/2 + 12mm,strong([halaman ini sengaja dikosongkan]))}
    else if not page-here("unnumbered"){
      if not main(){align(center,counter(page).display("i"))}
      else if page-here("chapter-start"){align(center,counter(page).display("1"))}
      else{align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))}
    }
  }
  set page(width:21.5cm,height:29.7cm,margin:if duplex{(inside:4cm,outside:3cm,top:4cm,bottom:3cm)}else{(left:4cm,right:3cm,top:4cm,bottom:3cm)},numbering:"i",header:none,footer:footer(),footer-descent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:33mm,height:37mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(37mm)}
  }
  let institution()=ctr([#upper(program)#linebreak()FAKULTAS EKONOMI DAN BISNIS#linebreak()UNIVERSITAS TELKOM#linebreak()#upper(city)#linebreak()#year],bold:true)
  let identity()=if named and has(names){ctr([Disusun Oleh:]);ctr([Nama: #names]);ctr([NIM: #id])}
  let requirement()=ctr([Diajukan sebagai salah satu syarat untuk memperoleh gelar#linebreak()#degree dari Program Studi #program])
  let cover()={
    ctr(upper(meta.title),bold:true)
    v(12mm)
    ctr(upper(work),bold:true)
    v(18mm)
    requirement()
    v(14mm)
    identity()
    v(1fr)
    logo()
    v(1fr)
    institution()
  }
  metadata("unnumbered")
  cover()
  next()
  counter(page).update(1)
  metadata("unnumbered")
  {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN JUDUL]}
  cover()
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let sig(role,n)=compact({ctr(role);v(20mm);ctr(if has(n){[(#n)]}else{line(length:45mm)})})
  let fields(..kv)=compact(grid(columns:(39mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  if named{
    if has(s("approval")) or advisors.len()>0{
      front([HALAMAN PENGESAHAN])
      v(7mm)
      ctr(upper(meta.title),bold:true)
      v(7mm)
      requirement()
      v(6mm)
      identity()
      v(1fr)
      logo()
      v(4mm)
      if level=="S3"{
        sig([Ketua Promotor,],advisors.at(0,default:""))
        grid(columns:(1fr,1fr),align:left+top,column-gutter:10mm,sig([Ko. Promotor 1,],advisors.at(1,default:"")),sig([Ko. Promotor 2,],advisors.at(2,default:"")))
      }else if advisors.len() < 2{sig([Pembimbing 1,],advisors.at(0,default:""))}
      else{grid(columns:(1fr,1fr),align:left+top,column-gutter:10mm,sig([Pembimbing 1,],advisors.at(0,default:"")),sig([Pembimbing 2,],advisors.at(1,default:"")))}
      s("approval")
      v(1fr)
      institution()
      next()
    }
    if has(s("originality")) or has(id){
      front([SURAT PERNYATAAN ORISINALITAS])
      compact([Saya yang bertanda tangan di bawah ini:])
      fields(([Nama Mahasiswa],names),([NIM],id),([Prodi],program),([Fakultas],[Ekonomi dan Bisnis]),([Universitas],[Universitas Telkom]))
      [Dengan ini menyatakan bahwa #lower(work) dengan judul:]
      ctr([“#meta.title”])
      if has(s("originality")){s("originality")}else{[Adalah benar-benar karya ilmiah yang saya susun sendiri, dan sumber kutipan dicantumkan sesuai aturan dan etika keilmuan. Penggunaan teknologi kecerdasan buatan (AI) dalam penyusunan karya ini dilakukan secara bertanggung jawab sesuai standar akademik.]}
      v(14mm)
      align(right,compact([#city, #g("approval_date")#linebreak()Hormat saya,#v(20mm)Materai/e-Materai#v(20mm)#names#linebreak()#id]))
      next()
    }
    if has(s("dedication")){front([HALAMAN PERSEMBAHAN KHUSUS]);v(1fr);align(center,s("dedication"));v(1fr);next()}
    if has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      if en{{show heading:set text(style:"italic");front([ABSTRACT])}}else{front([ABSTRAK])}
      set par(leading:single,spacing:single,first-line-indent:(amount:12.5mm,all:true),justify:true)
      if en{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.join(", ")]}
      next()
    }
  }
  summary()
  summary(en:true)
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
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=if x.func()==figure and query(figure.where(kind:x.kind,outlined:true)).len()==1{x.supplement}else{e.prefix()};block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if has(s("symbols")){front([DAFTAR SINGKATAN DAN NOTASI]);compact(s("symbols"));next()}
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
    let only=c.kind in (table,image) and query(figure.where(kind:c.kind,outlined:true)).len()==1
    block(width:100%,sticky:c.position==top,align(center,if only{[#c.supplement #c.body]}else{c}))
  }
  show ref:r=>context {
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (table,image) and query(figure.where(kind:e.kind,outlined:true)).len()==1{link(r.target,e.supplement)}else{r}
  }
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  show table.cell:c=>block(width:100%,inset:3pt,align(if c.y==0{center+top}else{left+top},c.body))
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none or p.body.func()!=table or f.caption==none{return f}
    let t=p.body
    let children=t.children
    let hd=children.first(default:none)
    if hd==none or hd.func()!=table.header{return f}
    let n=t.columns.len()
    let equal=t.columns.all(x=>x==auto)
    let available=145mm
    let opts=t.fields()
    let _=opts.remove("children")
    if equal{opts.insert("columns",(1fr,)*n)}
    opts.insert("inset",2pt)
    opts.insert("align",(_,y)=>if y<=1{center+top}else{left+top})
    opts.insert("stroke",(_,y)=>if y==0{none}else{(top:.5pt,bottom:.5pt,left:.5pt,right:.5pt)})
    let marker=("telkom-table-end",f.location())
    let cap=context{
      if here().page()>f.location().page(){
        let num=f.caption.counter.at(f.location()).first()
        let chap=counter(heading).at(f.location()).first()
        let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
        let prefix=if appendix{numbering("A",chap)}else{str(chap)}
        block(width:100%,above:0pt,below:0pt,inset:(bottom:6pt),align(center,compact([Tabel #if query(figure.where(kind:table,outlined:true)).len()>1{[#prefix.#num ]}#emph([(sambungan)])])))
      }
    }
    let footer-content=context{
      let ends=query(metadata.where(value:marker))
      block(width:100%,height:12.5pt,above:0pt,below:0pt,align(right,if ends.len()>0 and here().page() < ends.first().location().page(){emph([(bersambung)])}else{[]}))
    }
    let longer=not children.any(c=>c.func()==table.footer) and measure(t,width:available).height >= page.height - 7cm
    let new-header=table.header(table.cell(colspan:n,inset:0pt,stroke:none,cap),..hd.children)
    let rest=children.slice(1)
    let end-cell=block(height:4pt,metadata(marker))
    let footer-cell=block(inset:2pt,footer-content)
    let rows=if longer{rest+(table.cell(colspan:n,inset:0pt,stroke:none,end-cell),table.footer(repeat:true,table.cell(colspan:n,inset:0pt,stroke:none,footer-cell)))}else{rest}
    show table.cell:c=>if c.y==0 or c.body==end-cell or c.body==footer-cell{c.body}else{block(width:100%,inset:2pt,align(if c.y==1{center+top}else{left+top},c.body))}
    // Rebuild only the figure's table, never a table inside a table show rule.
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
    show heading.where(level:1):set text(size:12pt)
    show heading.where(level:1):set block(above:0pt,below:spacing+20.7pt,sticky:true)
    show heading.where(level:1):h=>upper(h)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering("1.1",..n)}},supplement:[Bab])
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
  if has(s("bibliography")){next();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:spacing)}
  if has(s("appendix")){
    next()
    metadata("appendix-start")
    set page(header:context {
      if not query(heading.where(supplement:[Lampiran])).any(h=>h.location().page()==here().page()){align(right,[(lanjutan)])}
    })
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
}
