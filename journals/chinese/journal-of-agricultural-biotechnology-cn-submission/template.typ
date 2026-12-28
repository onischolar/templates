#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let param(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affs=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=affs.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let name-with-unit(a,english:false)={
    let name=a.at("name_en",default:"")
    if english and has(name){name}else{a.name}
    let us=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unit-names).dedup()
    if unit-names.len()>1 and us.len()>0{super(us.map(n=>str(unit-names.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let units(english:false)={
    let result=()
    for (i,n) in unit-names.enumerate(){
      let u=affs.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let v=if english{if u!=none{u.name_en}}else{n}
      if has(v){result.push(if unit-names.len()>1{[#(i+1) #v]}else{v})}
    }
    result.join(if english{"; "}else{"；"})
  }
  let front(body,face:zh-serif,size:11pt,weight:"regular",after:5.5pt,sticky:false)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(left,body)
  })
  let labeled(label,value,english:false)=block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    value
  })
  front(meta.title,face:zh-serif,size:16pt,weight:"regular",after:8pt,sticky:true)
  if authors.len()>0{
    front(authors.map(a=>name-with-unit(a)).join("　"),face:zh-serif,size:11pt,sticky:true)
    if unit-names.len()>0{front(units(),size:10pt)}
    if has(param("corresponding_info")){front([\*通信作者：#param("corresponding_info")],size:9pt)}
  }
  if not meta.is_blind{
    let info=()
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("contact_address","通讯地址："),("received_date","收稿日期："),("revised_date","修回日期：")){
      if has(param(key)){info.push([#text(font:zh-strong,weight:"bold",label)#param(key)])}
    }
    if authors.len()==0 and has(param("corresponding_info")){info.push([通信作者：#param("corresponding_info")])}
    if (authors.len()==0 or not has(param("title_en"))) and has(param("corresponding_en")){info.push([Corresponding author: #param("corresponding_en")])}
    if info.len()>0{
      place(bottom,float:true,clearance:8pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for item in info{item;parbreak()}
      }))
    }
  }
  if has(slot("abstract")){labeled("摘要　",slot("abstract"))}
  if meta.keywords_list.len()>0{labeled("关键词　",meta.keywords_list.join("；"))}
  let codes=()
  if has(param("clc")){codes.push([中图分类号　#param("clc")])}
  if has(param("document_code")){codes.push([文献标识码　#param("document_code")])}
  if codes.len()>0{labeled("",codes.join(h(1.5em)))}
  if has(param("doi")){labeled("DOI: ",param("doi"),english:true)}
  if has(param("title_en")){
    front(param("title_en"),face:latin-serif,size:16pt,weight:"regular",after:7pt,sticky:true)
    if authors.len()>0{
      front(authors.map(a=>name-with-unit(a,english:true)).join(", "),face:latin-serif,size:11pt,sticky:true)
      let org=units(english:true)
      if has(org){front(org,face:latin-serif,size:10pt)}
      if has(param("corresponding_en")){front([\* Corresponding author: #param("corresponding_en")],face:latin-serif,size:9pt)}
    }
  }
  if has(slot("abstract-en")){labeled("Abstract　",slot("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{labeled("Keywords　",meta.keywords_en_list.join("; "),english:true)}
  let body=slot("body")
  let headings=if has(body){body.at("children",default:(body,)).filter(x=>x.func()==heading)}else{()}
  let first=headings.first(default:none)
  let numbered-zero=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      (n.first() - (if numbered-zero{1}else{0}),..n.slice(1)).map(str).join(".")
    }
  })
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:7pt,below:5.5pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,above:0pt,below:4pt,align(left,p.captions))
      p.body
    }else{
      align(center,p.body)
      block(width:100%,above:4pt,align(left,p.captions))
    }
    if p.note!=none{
      block(width:100%,above:4pt,align(left,p.note))
    }
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(body){body}
  if has(slot("appendix")){
    let appendix-content = slot("appendix")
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
  if not meta.is_blind and has(slot("acknowledgements")){
    block(above:6pt)[#text(font:zh-strong,weight:"bold")[致谢]　#slot("acknowledgements")]
  }
  let entries=slots.at("bib_entries",default:())
  let manual=slot("bib_manual")
  if entries.len()>0 or has(manual){
    block(width:100%,above:6pt,below:5pt,sticky:true,text(font:zh-strong,weight:"bold")[参考文献])
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    if has(manual){manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:5pt,entry-spacing:5pt)
    }else{
      let western=("en","de","fr","es","it","pt","nl","sv","da","no","fi","pl","cs","sk","el")
      let group(e)={
        let code=e.lang.split("-").first()
        if code=="zh"{0}
        else if code=="ja"{1}
        else if code in western{2}
        else if code=="ru"{3}
        else{4}
      }
      let sequence=entries.sorted(key:e=>(group(e),e.order))
      if sequence.len()>0{
        oni-bib-default(mode:"hanging",entries:sequence,hanging-indent:2em,leading:5pt,entry-spacing:5pt)
      }
    }
  }
}
