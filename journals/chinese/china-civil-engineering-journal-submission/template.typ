#import "/__oni__/prelude.typ": *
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
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let proof=not blind and m("editor_layout")==true
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  let footer=context if proof and calc.odd(here().page()){
    let first=people.at(0,default:(:))
    let who=first.at("name",default:"")
    let title=if m("running_title")!=""{m("running_title")}else{meta.title}
    let issue=(m("editorial_date"),m("volume"),m("issue"))
    set text(font:song,size:7.5pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    line(length:100%,stroke:.4pt)
    grid(columns:(1fr,auto),column-gutter:5pt,align:(left,right),
      [#if who!=""{[#who#if people.len()>1{[等]}　]}#title],
      [#if issue.first()!=""{[#issue.first()　]}#if issue.at(1)!=""{[第#issue.at(1)卷　]}#if issue.last()!=""{[第#issue.last()期　]}丨 #counter(page).display("001")])
  }
  set page(paper:"a4",margin:(x:45.35pt,top:90.7pt,bottom:42.55pt),columns:2,header:none,footer:footer,footer-descent:5pt,numbering:none)
  set columns(gutter:21.2pt)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let units(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let centerline(c,font:song,size:10.5pt,leading:3pt)=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,top-edge:size,bottom-edge:0pt))
  })
  let names(english:false)={
    let key=if english{"name_en"}else{"name"}
    let rows=people.filter(a=>a.at(key,default:"")!="").map(a=>{
      let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
      [#a.at(key)#if nums.len()>0{super(nums.join(","))}]
    })
    if rows.len()>0{
      v(7pt)
      centerline(text(style:if english{"italic"}else{"normal"},rows.join(if english{", "}else{[　]})),font:if english{latin-serif}else{kai},size:if english{9pt}else{12pt})
    }
  }
  let affiliations(english:false)={
    set text(font:if english{latin-serif}else{kai},style:if english{"italic"}else{"normal"},size:7.5pt,top-edge:7.5pt)
    set par(first-line-indent:0pt,hanging-indent:7.5pt,leading:3pt,spacing:4pt,justify:false)
    for (i,u) in all.enumerate(){
      let value=if not english{u}else{
        people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
      }
      if value not in (none,""){[#(i+1). #value];parbreak()}
    }
  }
  let item(lead,c,english:false,bold:true)=if c not in (none,"",[]){
    let size=if english{10.5pt}else{9pt}
    block(width:100%,above:3pt,below:0pt,{
      set text(font:if english{latin-serif}else{song},size:size,top-edge:size)
      set par(first-line-indent:0pt,leading:15pt-size,spacing:15pt-size)
      [#text(font:if english{latin-serif}else{hei},weight:if bold{"bold"}else{"regular"},lead)#c]
    })
  }
  {
    set page(columns:1,margin:(left:48pt,right:8pt,top:68pt,bottom:36.8pt))
    centerline(strong(meta.title),font:hei,size:22pt,leading:5pt)
    names()
    v(8pt)
    grid(columns:(110pt,1fr),column-gutter:10pt,affiliations(),{
      item([摘要：],s("abstract"))
      if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("；"))}
      if m("clc")!="" or m("doc_code")!="" or proof and m("article_number")!=""{
        item([],[#if m("clc")!=""{[中图分类号：#m("clc")　]}#if m("doc_code")!=""{[文献标识码：#m("doc_code")　]}
          #if proof and m("article_number")!=""{[文章编号：#m("article_number")]}],bold:false)
      }
      if proof and m("doi")!=""{item([DOI: ],m("doi"),english:true,bold:false)}
    })
    if m("title_en")!=""{v(12pt);centerline(strong(m("title_en")),font:latin-serif,size:12pt,leading:4pt)}
    names(english:true)
    v(7pt)
    grid(columns:(110pt,1fr),column-gutter:10pt,affiliations(english:true),{
      item([Abstract: ],s("abstract-en"),english:true)
      if meta.keywords_en_list.len()>0{item([Keywords: ],meta.keywords_en_list.join("; "),english:true,bold:false)}
      let emails=people.filter(a=>a.at("corresponding",default:false)==true).map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
      if emails.len()>0{item([E-mail: ],emails.map(e=>link("mailto:"+e)).join("; "),english:true)}
    })
    if not blind{
      let f=s("funding")
      let bio=s("first-author-bio")
      let date=if proof{m("received")}else{""}
      if (f,bio,date)!=([],[],""){
        place(bottom,float:true,clearance:8pt,move(dx:120pt,block(width:416pt,{
          set text(size:7.5pt,top-edge:7.5pt)
          set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
          if f!=[]{[基金项目：#f];parbreak()}
          if bio!=[]{[作者简介：#bio　]}
          if date!=""{[收稿日期：#date]}
        })))
      }
    }
  }
  let nodes=slots.body.at("children",default:(slots.body,))
  let i=nodes.position(x=>x.func()==heading and x.depth==1)
  let intro=i!=none and repr(nodes.at(i).body).match(regex("引\\s*言|前言|绪论|[Ii]ntroduction"))!=none
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set text(font:hei,size:12pt,top-edge:12pt,weight:"bold")
  show heading.where(level:2):set text(font:hei,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:song,size:10.5pt,weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:song,size:9pt,weight:"bold")
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:hei,size:9pt,top-edge:9pt,weight:"bold")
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
  show table:set text(font:song,size:7.5pt,weight:"regular")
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
    {
      show heading:h=>block(sticky:true,above:6pt,below:6pt,text(h.body,font:hei,weight:"bold",size:12pt,top-edge:12pt))
      keep-label(introductory,heading(level:1,numbering:none,introductory.body))
    }
    let rest=nodes.slice(i+1)
    let edge=rest.position(x=>x.func()==heading and x.depth==1)
    let split=if edge==none{rest.len()}else{edge}
    for q in rest.slice(0,split){
      if q.func()==heading{
        {
          show heading:h=>block(sticky:true,above:6pt,below:6pt,text(h.body,font:hei,weight:"bold",size:10.5pt))
          keep-label(q,heading(level:q.depth,numbering:none,q.body))
        }
      }else{q}
    }
    rest.slice(split).join()
  }else{slots.body}
  if s("appendix")!=[]{render-appendix(s("appendix"))}
  if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if slots.bibliography not in (none,[],[ ]){
    block(sticky:true,above:9pt,below:4pt,text(font:hei,size:9pt,weight:"bold")[参考文献])
    {set text(size:9pt,top-edge:9pt);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if not blind and s("author-bio")!=[]{
    block(above:7pt,{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      s("author-bio")
    })
  }
}
