#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let aa=if named{meta.authors}else{()}
  let entries=if named{g("affiliation_lines").split("\n").filter(x=>x!="").map(x=>x.split("|"))}else{()}
  let known=entries.map(x=>x.first()).filter(x=>x!="").dedup()
  let blocks(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let units=aa.map(blocks).flatten().dedup()
  let symbol(i)=("*","+","†","‡","§","¶").at(calc.rem(i,6))* (calc.floor(i/6)+1)
  let marks(a)=blocks(a).map(u=>symbol(units.position(x=>x==u))).join(", ")
  let width=210mm-2*22mm
  set columns(gutter:7.5mm)
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:2.1pt,spacing:2.1pt)
  let C(c)=align(center,block(width:100%,{set par(first-line-indent:0pt,justify:false);c}))
  let F(c)=block(width:100%,{set par(first-line-indent:0pt);c})
  let tf(c,face:zh-serif,size:10.5pt,weight:"regular")=text([#c],font:face,size:size,weight:weight)
  let contacts=aa.filter(a=>a.at("corresponding",default:false))
  let note-items=(if named{slots.at("funding",default:none)}else{none},if named{slots.at("correspondence",default:none)}else{none},if named{slots.at("author-notes",default:none)}else{none})
  let title-info=named and (note-items.at(0) not in (none,[]) or note-items.at(2) not in (none,[]))
  let has-contact=named and (note-items.at(1) not in (none,[]) or contacts.any(a=>a.at("email",default:"")!=""))
  let has-info=title-info or has-contact
  let info={
    if title-info {
      [1) ]
      if note-items.at(0) not in (none,[]){[基金项目：#note-items.at(0)]}
      if note-items.at(2) not in (none,[]){if note-items.at(0) not in (none,[]){linebreak()};note-items.at(2)}
      if has-contact{linebreak()}
    }
    if has-contact {
      [2) 通信作者：]
      if note-items.at(1) not in (none,[]){note-items.at(1);linebreak()}
      for a in contacts{
        let email=a.at("email",default:"")
        if email!=""{[#a.name，E-mail: #link("mailto:"+email,email)];linebreak()}
      }
    }
  }
  let writers(en:false)={
    let key=if en{"name_en"}else{"name"}
    let names=aa.filter(a=>a.at(key,default:"")!="").map(a=>{
      [#a.at(key)#if marks(a)!=""{super(marks(a))}#if a in contacts and has-contact{super("2)")}]
    })
    if names.len()>0{C(tf(names.join(h(1.3em)),face:if en{latin-serif}else{zh-kai}))}
    for (i,u) in units.enumerate(){
      let item=entries.find(x=>x.first()==u)
      let native=aa.map(a=>a.at("affiliation_list",default:())).flatten().filter(x=>x.at("name",default:"")==u).map(x=>x.at("name_en",default:"")).filter(x=>x!=none and x!="").at(0,default:"")
      let v=if not en{u}else if item!=none{item.at(1,default:"")}else{native}
      if v!=""{C(tf([#super(symbol(i)) (#v)],face:if en{latin-serif}else{zh-kai},size:if en{9pt}else{10.5pt}))}
    }
  }
  let first-note=block(width:(width - 7.5mm)/2,{
    set text(size:8pt); set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    line(length:31mm,stroke:.5pt); v(2pt); info
  })
  let front={
    set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt,justify:true)
    C(tf([#meta.title#if title-info{super("1)")}],face:zh-sans,size:22pt,weight:"bold"))
    if aa.len()>0{v(4pt);writers()}
    v(6pt)
    if "abstract" in slots{F({set par(leading:1.8pt,spacing:1.8pt);text(size:9pt)[#tf([摘要],face:zh-sans,size:9pt,weight:"bold") #slots.abstract]})}
    if meta.keywords_list.len()>0{F(text(size:9pt)[#tf([关键词],face:zh-sans,size:9pt,weight:"bold") #meta.keywords_list.join(", ")])}
    let fields=(
      if g("clc")!=""{[*中图分类号*: #g("clc")]}else{[]},
      if g("document_code")!=""{[*文献标识码*: #g("document_code")]}else{[]},
    ).filter(x=>x!=[])
    if fields.len()>0{F(text(size:9pt)[#fields.join(h(1em))])}
    if g("title_en")!=""{v(8pt);C(tf(upper(g("title_en")),face:latin-serif,size:14pt,weight:"bold"))}
    if aa.len()>0{writers(en:true)}
    if "abstract-en" in slots{v(5pt);F(text(font:latin-serif)[*Abstract* #slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0{F(text(font:latin-serif)[*Key words* #meta.keywords_en_list.join(", ")])}
  }
  context{
  let room=if has-info{measure(first-note,width:(width - 7.5mm)/2).height}else{0pt}
  let in-flow=room>90pt
  let fm=if in-flow{0pt}else{room}
  let pf=context if has-info and not in-flow and here().page()==1{first-note}
  let frame=(paper:"a4",margin:(x:22mm,top:19.5mm,bottom:19.5mm+fm),header:none,numbering:none,footer:pf,footer-descent:7pt)
  set page(..frame,columns:2)
  let opening={front;if in-flow{v(9pt);first-note}}
  if measure(opening,width:width).height > 241mm-fm{
    set page(..frame,columns:1)
    opening
    set page(..frame,columns:2)
  }else{
    place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,opening))
  }
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:2pt)
  let hs(..n)={let a=n.pos();if a.len()==0{[]}else if a.len()<=3{numbering("1.1",..a)}else{numbering("(1)",a.last())}}
  set heading(numbering:hs)
  show heading:h=>context block(width:100%,sticky:true,above:9.9pt,below:if h.depth==1{9.9pt}else{2.1pt},F({
    let n=counter(heading).at(h.location())
    tf([#if h.numbering!=none and n.len()>0{numbering(h.numbering,..n);sym.space.quad}#h.body],face:zh-sans,size:if h.depth==1{12pt}else{10.5pt},weight:"bold")
  }))
  set math.equation(numbering:"(1)",number-align:end)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:"algorithm"):f=>{
    set block(above:5pt,below:5pt)
    show line:h=>block(above:3pt,below:3pt,h)
    f
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  let translation(f,k,label)=context if f.numbering!=none and g(k)!=""{
    let sel=figure.where(kind:f.kind)
    let n=counter(sel).at(f.location()).at(0,default:0)
    let english=if n>0{g(k).split("\n").at(n - 1,default:"")}else{""}
    if english!=""{C(tf([#label #numbering(f.numbering,n)#h(.7em)#english],face:latin-serif))}
  }
  show figure.where(kind:image):f=>{
    show figure.caption:c=>[#c#translation(f,"figures_en","Fig.")]
    f
  }
  show figure.where(kind:table):f=>{
    show figure.caption:c=>block(sticky:true,[#c#translation(f,"tables_en","Table")])
    f
  }
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:2.8pt,y:2.5pt))
  show table:t=>block(breakable:t.children.len()>24,stroke:(bottom:.75pt),t)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  show link:l=>{show regex("\\S{32,}"):r=>r.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws);l}
  let body=if slots.body.has("children"){slots.body.children}else{(slots.body,)}
  let hit=body.position(x=>x.func()==heading and x.depth==1)
  if hit!=none and body.at(hit).body.at("text",default:"")=="引言"{
    let item=body.at(hit)
    body.slice(0,hit).join()
    let clean=heading(numbering:none)[引 言]
    let tag=item.at("label",default:none)
    if tag==none{clean}else{[#clean#tag]}
    body.slice(hit+1).join()
  }else{slots.body}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{render-appendix(slots.appendix, bare:{heading(numbering:none)[附录]})}
  if named and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  if (if meta.is_blind{"data-availability-blind"}else{"data-availability"}) in slots{heading(depth:2,numbering:none)[数据可用性声明];slots.at((if meta.is_blind{"data-availability-blind"}else{"data-availability"}))}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){heading(depth:2,numbering:none)[参考文献];render-bib(slots.bibliography,size:7.5pt,leading:2.3pt,entry-spacing:0pt)}
  if named and "contact" in slots{slots.contact}
  }
}
