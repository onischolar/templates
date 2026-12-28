#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let width=470.2pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:70.9pt,columns:2,header:none,footer:none,numbering:none)
  set columns(gutter:36pt)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let units(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if key=="affiliation"{"name"}else{"name_en"},default:""))
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let marked=corr!=none and corr!=people.first()
  let centerline(c,font:song,size:10.5pt,leading:3pt)=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      centerline(valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if nums.len()>0 or (marked and a==corr){super([#if marked and a==corr{[\*]}#nums.join(",")])}]
      }).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},size:if english{10.5pt}else{14pt})
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){[#(i+1). #value]}
      }).filter(x=>x!=none)
      if rows.len()>0{v(3pt);centerline([(#rows.join(if english{"; "}else{"；"}))],font:if english{latin-serif}else{song})}
    }
  }
  let item(lead,c,font:kai)=block(width:100%,above:3pt,below:0pt,{
    set text(font:font,size:10.5pt)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
    [#text(font:if font==kai{hei}else{latin-serif},weight:if font==kai{"regular"}else{"bold"},lead)#c]
  })
  let front()=pad(x:24pt,{
    centerline(meta.title,font:hei,size:18pt,leading:9pt)
    if people.len()>0{v(7pt);author-lines()}
    if s("abstract")!=[]{v(5pt);item([摘要：],s("abstract"))}
    if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("；"))}
    if m("clc")!="" or m("doc_code")!=""{item([],[#if m("clc")!=""{[中图分类号：#m("clc")　]}#if m("doc_code")!=""{[文献标志码：#m("doc_code")]}],font:song)}
    if m("title_en")!=""{v(10pt);centerline(m("title_en"),font:latin-serif,size:15pt,leading:7.5pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(7pt);author-lines(english:true)}
    if s("abstract-en")!=[]{v(5pt);item([Abstract: ],s("abstract-en"),font:latin-serif)}
    if meta.keywords_en_list.len()>0{item([Keywords: ],meta.keywords_en_list.join("; "),font:latin-serif)}
    if not blind{
      let dates=((m("received"),"Received"),(m("revised"),"Received in revised form"),(m("accepted"),"Accepted")).filter(x=>x.first()!="")
      if dates.len()>0{item([Publication history: ],dates.map(x=>x.last()+" "+x.first()).join("; "),font:latin-serif)}
      if s("funding-en")!=[]{item([Funding: ],s("funding-en"),font:latin-serif)}
      if s("corresponding-bio-en")!=[]{item([\*Corresponding author: ],s("corresponding-bio-en"),font:latin-serif)}
    }
    v(8pt)
  })
  let notes=if blind{()}else{
    let dates=((m("received"),"收稿"),(m("revised"),"修回"),(m("accepted"),"录用")).filter(x=>x.first()!="")
    let first=people.at(0,default:(:))
    let bio(a)={
      let desc=a.at("biography",default:"")
      let email=a.at("email",default:"")
      [#a.at("name",default:"") #desc#if email!=""{[　E-mail：#link("mailto:"+email)]}]
    }
    (
      if dates.len()>0{[出版历程：#dates.map(x=>x.join()).join("，")]},
      if s("funding")!=[]{[基金项目：#s("funding")]},
      if s("author-bio")!=[]{[作者简介：#s("author-bio")]}else if first.at("biography",default:"")!="" or first.at("email",default:"")!=""{[作者简介：#bio(first)]},
      if marked or s("corresponding-bio")!=[]{[\*通信作者：#if s("corresponding-bio")!=[]{s("corresponding-bio")}else{bio(corr)}]},
    ).filter(x=>x!=none)
  }
  context if measure(front(),width:width).height<=500pt{
    place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))
  }else{
    set page(columns:1)
    front()
  }
  if notes.len()>0{
    place(bottom,scope:"parent",float:true,clearance:6pt,block(width:100%,{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      notes.join(parbreak())
    }))
  }
  let nodes=slots.body.at("children",default:(slots.body,))
  let first=nodes.find(x=>x.func()==heading and x.depth==1)
  let zero=first!=none and repr(first.body).match(regex("引\\s*言|[Ii]ntroduction"))!=none
  set heading(numbering:(..xs)=>{
    let ns=xs.pos()
    if ns.len()>3{none}else{(str(ns.first()-(if zero{1}else{0})),..ns.slice(1).map(str)).join(".")}
  })
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set text(font:hei,size:14pt,top-edge:14pt,weight:"regular")
  show heading.where(level:2):set text(font:hei,size:12pt,top-edge:12pt,weight:"regular")
  show heading.where(level:3):set text(font:kai,size:10.5pt,weight:"bold")
  show heading.where(level:4):h=>block(sticky:true,text(h.body,font:kai,style:"italic",weight:"bold"))
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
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
  slots.body
  if s("appendix")!=[]{
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    block(sticky:true,above:9pt,below:4pt,text(font:hei,weight:"regular")[参考文献：#linebreak()#text(font:latin-serif,weight:"bold")[References:]])
    {set text(size:9pt,top-edge:9pt);set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
}
