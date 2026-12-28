
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let filled(v)=v!=none and v!=""
  let relations=authors.map(a=>a.affiliation_list).flatten()
  let units=relations.map(a=>a.name).filter(filled).dedup()
  let en-unit(u)={
    let hit=relations.find(x=>x.name==u and filled(x.at("name_en",default:none)))
    if hit!=none {hit.name_en}
  }
  let names(en:false)={
    let k=if en {"name_en"}else{"name"}
    let show-auth=authors.filter(a=>filled(a.at(k,default:none)))
    let show-units=units.filter(u=>not en or en-unit(u)!=none)
    if show-auth.len()>0 {
      align(center,block(sticky:true,above:5pt,below:5pt,show-auth.map(a=>{
        let n=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in show-units).map(u=>str(units.position(x=>x==u)+1))
        [#a.at(k)#if units.len()>1 and n.len()>0 {super(n.join(","))}]
      }).join(if en {", "}else{"，"})))
      if show-units.len()>0 {
        let line=show-units.map(u=>[#if units.len()>1 {[#(units.position(x=>x==u)+1). ]}#if en {en-unit(u)}else{u}]).join(if en {"; "}else{"；"})
        align(center,block(sticky:en,below:10pt,if en {[(#line)]}else{[（#line）]}))
      }
    }
  }
  let m(k)=value(k)
  let q(k)=slots.at(k,default:none)
  let basis=(latin-serif,zh-serif).flatten()
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let section(n)=block(sticky:true,above:14.4pt,below:5pt,text(font:hei,size:10.5pt,weight:"bold",n))
  let fld(k,v,sticky:false)=if filled(v){block(width:100%,above:4pt,below:4pt,sticky:sticky,[#strong(k)#v])}
  let cn-fld(k,v)=if filled(v){
   block(width:100%,inset:(left:21pt),above:0pt,below:0pt,{
    set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:2.4pt,spacing:2.4pt)
    [#text(font:hei,weight:"bold",k)#v]
   })
  }
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:basis,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:2.4pt,spacing:2.4pt)
  
  set footnote.entry(separator:line(length:32mm,stroke:.45pt),clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:basis,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let science=m("heading_style")=="science"
  set heading(numbering:(..n)=>{
   let a=n.pos()
   if science{numbering(if a.len()==1{"1."}else{"1.1"},..a)}else{
    numbering(if a.len()==1{"一、"}else if a.len()==2{"（一）"}else if a.len()==3{"1、"}else{"（1）"},a.last())
   }
  })
  show heading:it=>context{
   set par(first-line-indent:0pt,justify:false)
   let size=if it.level==1{14pt}else{12pt}
   set text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt)
   block(sticky:true,above:8pt,below:5pt,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}#it.body])
  }
  show quote.where(block:true):it=>block(width:100%,inset:(left:21pt),above:6pt,below:6pt,{
   set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:21pt,all:true),leading:2.4pt,spacing:2.4pt)
   it.body
  })
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:t=>{
   let h=t.children.at(0,default:none)
   if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
    table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
   }else{t}
  }
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:basis,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(sticky:true,it)
  set math.equation(numbering:(..n)=>numbering("(1)",..n.pos()),number-align:right+horizon)
  {
   set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
   align(center,block(sticky:true,below:9pt,text(font:hei,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold",meta.title)))
   if named {
    names()
    fld("作者简介：",m("author_biography"))
    fld("基金项目：",m("funding"))
   }
  }
  cn-fld("摘　要：",q("abstract"))
  if meta.keywords_list.len()>0{cn-fld("关键词：",meta.keywords_list.join("；"))}
  v(14.4pt)
  slots.body
  if filled(q("appendix")) and q("appendix")!=[]{render-appendix(q("appendix"))}
  {
   set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
   if named and filled(q("acknowledgements")) and q("acknowledgements")!=[]{section[致谢];q("acknowledgements")}
   if slots.bibliography not in (none,[],[ ]){
    section[参考文献：]
    set text(font:basis,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    let ordered=slots.bib_entries.filter(e=>e.lang=="zh")+slots.bib_entries.filter(e=>e.lang!="zh")
    {
      slots.at("bib_manual", default: none)
      if slots.bib_entries.len()>0 {
        oni-bib-default(mode:"hanging",entries:ordered)
      }
    }
   }
   if filled(m("title_en")){align(center,block(sticky:true,above:10pt,below:6pt,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",m("title_en"))))}
   if named{names(en:true)}
   fld("Abstract: ",q("abstract-en"),sticky:meta.keywords_en_list.len()>0)
   if meta.keywords_en_list.len()>0{fld("Key words: ",meta.keywords_en_list.join("; "))}
  }
}
