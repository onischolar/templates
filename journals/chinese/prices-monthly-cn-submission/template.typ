#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()} else {meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(contents,face:zh-serif,size:11pt,weight:"regular",where:left,gap:6pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:where==left)
    align(where,contents)
  })
  let author(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and has(n){n}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(n=>str(units.position(u=>u==n)+1)).join(","))}
  }
  let orgs(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let e=raw.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let v=if en{if e!=none{e.name_en}}else{n}
      if has(v){out.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if en{"; "}else{"；"})
  }
  row(meta.title,face:zh-strong,size:18pt,weight:"bold",where:center,gap:12pt,sticky:true)
  if authors.len()>0 {
    row(authors.map(a=>author(a)).join("　"),face:zh-kai,size:12pt,where:center,sticky:true)
    if units.len()>0 {row([（#orgs()）],size:10.5pt,where:center,gap:9pt)}
  }
  if not meta.is_blind {
    let notes=()
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")){
      if has(field(k)){notes.push([#text(font:zh-strong,label)#field(k)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for n in notes{n;parbreak()}
      }))
    }
  }
  if has(part("abstract")){row([#text(font:zh-strong,weight:"bold")[内容摘要：]#part("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("doi","DOI: ")){
    if has(field(k)){codes.push([#text(font:zh-strong,label)#field(k)])}
  }
  if codes.len()>0{row(codes.join(h(1.5em)),size:10pt,gap:9pt)}
  if has(field("title_en")){
    row(field("title_en"),face:latin-serif,size:14pt,weight:"bold",where:center,gap:8pt,sticky:true)
    if authors.len()>0{
      row(authors.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:11pt,where:center)
      let u=orgs(en:true)
      if has(u){row([( #u )],face:latin-serif,size:10pt,where:center,gap:8pt)}
    }
  }
  if has(part("abstract-en")){row([#strong[Abstract:] #part("abstract-en")],face:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:10.5pt)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){part("body")}
  if has(part("appendix")){
    let appendix-content = part("appendix")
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
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    row([参考文献],face:zh-strong,size:12pt,weight:"bold",gap:6pt,sticky:true)
    set par(justify:false)
    render-bib(part("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
}
