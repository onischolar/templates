#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let fang=zh-fangsong
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:59.55pt,y:85.05pt),header:none,footer:none,numbering:none)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:8.8pt,spacing:8.8pt,first-line-indent:(amount:22pt,all:true),justify:true)
  let units(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let revised=not blind and m("revised_manuscript")==true
  let centerline(c,font:song,size:10.5pt,leading:3pt,weight:"regular")=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      centerline(valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if nums.len()>0{super([#nums.join(",")])}]
      }).join(if english{", "}else{"，"}),font:if english{latin-serif}else{fang},size:10.5pt,weight:if english{"bold"}else{"regular"})
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){[#(i+1) #value]}
      }).filter(x=>x!=none)
      if rows.len()>0{v(3pt);centerline([(#rows.join(if english{"; "}else{[；#linebreak()]}))],font:if english{latin-serif}else{song},size:9pt)}
    }
  }
  let item(lead,c,english:false)=block(width:100%,above:3pt,below:0pt,{
    let size=if english{10.5pt}else{9pt}
    set text(font:if english{latin-serif}else{song},size:size,top-edge:size)
    set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
    [#strong(lead)#c]
  })
  let notes=if blind{()}else{
    let first=people.at(0,default:(:))
    let person(a)=if a!=none and a.at("name",default:"")!=""{
      let bio=a.at("biography",default:"")
      let email=a.at("email",default:"")
      [#a.name#if bio!=""{[，#bio]}#if email!=""{[，#link("mailto:"+email)]}]
    }else{[]}
    let lead=if s("first-author-bio")!=[]{s("first-author-bio")}else{person(first)}
    let corresponding=if s("corresponding-bio")!=[]{s("corresponding-bio")}else{person(corr)}
    (
      if revised and (m("received")!="" or m("revised")!=""){[#if m("received")!=""{[#strong[收稿日期：]#m("received")　]}#if m("revised")!=""{[#strong[修回日期：]#m("revised")]}]},
      if corresponding!=[]{[#strong[通信作者：]#corresponding]},
      if lead!=[] and (corr!=first or s("first-author-bio")!=[]){[#strong[第一作者：]#lead]},
      if s("funding")!=[]{[#strong[基金项目：]#s("funding")]},
    ).filter(x=>x!=none)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:8pt,block(width:100%,{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      notes.join(parbreak())
    }))
  }
  if m("article_type")!=""{
    block(above:0pt,below:4pt,{
      set par(first-line-indent:0pt)
      text(font:hei,size:12pt)[文章类型：#m("article_type")]
    })
  }
  if revised and m("doi")!=""{
    block(above:2pt,below:4pt,{
      set par(first-line-indent:0pt)
      text(font:latin-serif,size:9pt)[#strong[DOI: ]#m("doi")]
    })
  }
  centerline(strong(meta.title),font:hei,size:16pt,leading:5pt)
  if people.len()>0{v(5pt);author-lines()}
  if s("abstract")!=[]{v(6pt);item([摘要：],s("abstract"))}
  if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("；"))}
  if m("clc")!=""{item([中图分类号：],m("clc"))}
  if m("title_en")!=""{v(8pt);centerline(strong(m("title_en")),font:latin-serif,size:16pt,leading:5pt)}
  if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);author-lines(english:true)}
  if s("abstract-en")!=[]{v(7pt);item([Abstract: ],s("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{item([Key words: ],meta.keywords_en_list.join("; "),english:true)}
  v(9pt)
  let nodes=slots.body.at("children",default:(slots.body,))
  let i=nodes.position(x=>x.func()==heading and x.depth==1)
  let intro=i!=none and repr(nodes.at(i).body).match(regex("引\\s*言|前言|绪论|[Ii]ntroduction"))!=none
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt)
  show heading:set block(sticky:true,above:3pt,below:3pt)
  show heading.where(level:1):set text(font:fang,size:14pt,top-edge:14pt,weight:"regular")
  show heading.where(level:2):set text(font:song,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:song,size:10.5pt,weight:"regular")
  show raw.where(block:true):oni-raw-block
  show link:l=>{
    show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws)
    l
  }
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:song,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):x=>if x.body.func()==align{x}else{
        context centerline([Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #x.body],font:latin-serif,size:9pt)
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cap=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context centerline([Table #f.caption.counter.display(f.caption.numbering) #it.body],font:latin-serif,size:9pt)
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(cap,table.hline(stroke:.6pt),..hdr.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.6pt))
      }else{t}
    }
    f
  }
  if intro{
    nodes.slice(0,i).join()
    let introductory=nodes.at(i)
    preserve-heading(introductory,heading(depth:1,numbering:none,outlined:false,[引　言]))
    let rest=nodes.slice(i+1)
    let edge=rest.position(x=>x.func()==heading and x.depth==1)
    let split=if edge==none{rest.len()}else{edge}
    for q in rest.slice(0,split){
      if q.func()==heading{
        preserve-heading(q,heading(depth:q.depth,numbering:none,outlined:false,text(q.body,weight:"bold")))
      }else{q}
    }
    rest.slice(split).join()
  }else{slots.body}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if s("appendix")!=[]{ render-appendix(s("appendix")) }
  if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if s("notation")!=[]{
    block(sticky:true,above:6pt,below:6pt,align(center,text(font:hei)[符 号 说 明]))
    block({
      set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
      s("notation")
    })
  }
  if slots.bibliography not in (none,[]){
    block(sticky:true,above:3pt,below:3pt,text(font:hei,weight:"bold",size:10.5pt)[参考文献])
    {set text(size:9pt,top-edge:9pt);set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false);(slots.at("bib_manual", default: none))}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
}
