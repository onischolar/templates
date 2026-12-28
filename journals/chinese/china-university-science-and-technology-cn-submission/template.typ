#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    let listed=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")
    if listed.len()>0{listed}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let people()=aa.enumerate().map(((i,a))=>{
    let n=a.name
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    let star=pv("corresponding_authors").split(",").map(str.trim).contains(str(i+1))
    if n!=""{[ #n#if star or (ids!="" and units.len()>1){super((if units.len()>1{ids}else{""})+(if star{"*"}else{""}))} ]}else{[]}
  }).filter(x=>x!=[]).join([，])
  let affiliations()={
    let data=units.enumerate().map(((i,u))=>{
      let v=u
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join([；]))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let header={
    row([中国高校科技],size:9pt,step:12pt,centred:true)
    v(6pt)
    row([CHINA UNIVERSITY SCIENCE & TECHNOLOGY],size:9pt,step:12pt,font:ens,centred:true)
    move(dy:7.4pt,line(length:100%,stroke:.75pt))
  }
  let footer=context{
    move(dy:4pt,line(length:100%,stroke:.75pt))
    pad(left:18pt,row(str(here().page()),size:9pt,step:11pt,font:ens))
  }
  let base=(paper:"a4",margin:(left:17.5mm,right:16mm,top:26.5mm,bottom:25mm),header:header,header-ascent:2.7mm,footer:footer,footer-descent:0pt,numbering:none)
  let details={
    if not blind{
            field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      field([作者简介：],if has("biography"){slots.biography}else{g("first_author")},size:7.5pt,step:11pt,head:zh)
      field([通信作者：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  let front={
    if meta.title!=""{row(meta.title,size:26pt,step:29pt,font:zh-sans,centred:true,after:14pt)}
    if aa.len()>0{
      row(people(),size:12pt,step:16pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:9pt,step:16pt,font:(..latin-serif,..zh-kai),centred:true)}
    }
    if has("abstract"){field([摘 要：],slots.abstract,size:9pt,step:16pt,font:(..latin-serif,..zh-kai))}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:16pt,font:(..latin-serif,..zh-kai))}
    let ids=(("classification",[中图分类号：]),("document_code",[文献标识码：]),("manuscript_no",[文章编号：]),).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if ids.len()>0{row(ids.map(((k,t))=>[#t#g(k)]).join(h(.8em)),size:9pt,step:16pt,font:(..latin-serif,..zh-kai))}
    v(12pt)
  }
  set text(font:(..latin-serif,..zh-fangsong),size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  set page(..base)
  front
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:10.5pt,font:zh-sans,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  show heading.where(level:4):set text(size:10.5pt,font:zh)
  show heading.where(level:1):set par(leading:6pt,spacing:6pt)
  show heading.where(level:2):set par(leading:5.25pt,spacing:5.25pt)
  show heading.where(level:3):set par(leading:3.15pt,spacing:3.15pt)
  show heading.where(level:4):set par(leading:3.15pt,spacing:3.15pt)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:9pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  slots.body
  if has("appendix"){
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10.5pt,step:15pt)}
  details
  if slots.bibliography not in (none,[]){
    row([参考文献：],size:9pt,step:13pt,font:zh,w:"bold")
    set text(size:8.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    slots.bibliography
  }
  if not blind{field([作者联系方式：],g("contact"),size:8.5pt,step:13.5pt,head:zh)}
}
