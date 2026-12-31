#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let present(x)=x not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  // The editorial guidelines restart the circled footnote sequence independently on every page.
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt,separator:line(length:30%,stroke:.5pt))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)

  let line-item(c,size:10.5pt,font:zh-serif,weight:"regular",position:left,gap:5pt,stick:false)=block(width:100%,sticky:stick,below:gap,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:position==left)
    align(position,c)
  })
  let byline(en:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    if en and present(e){e}else{a.name}
  }).join(if en{", "}else{"　"})
  let institute(en:false)=affiliations.map(a=>if en{a.at("name_en",default:"")}else{a.name}).filter(present).dedup().join(if en{"; "}else{"；"})

  if present(get("section")){line-item(get("section"),font:zh-kai,gap:9pt)}
  line-item(meta.title,size:20pt,font:zh-serif,weight:"bold",position:center,gap:10pt,stick:true)
  if authors.len()>0{
    line-item(byline(),size:13pt,position:center,stick:true)
    if present(institute()){line-item([（#institute()）],position:center,stick:present(slot("abstract")))}
  }
  if present(slot("abstract")){
    line-item([#strong[内容摘要：]#slot("abstract")],stick:meta.keywords_list.len()>0)
  }
  if meta.keywords_list.len()>0{
    line-item([#strong[关键词：]#meta.keywords_list.join("；")])
  }
  if not meta.is_blind and present(get("funding")){
    line-item([#strong[基金项目：]#get("funding")],gap:9pt)
  }
  let codes=()
  for (k,l) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if present(get(k)){codes.push([#strong[#l]#get(k)])}
  }
  if codes.len()>0{line-item(codes.join(h(1.5em)),size:9pt)}
  if present(get("doi")){line-item([#strong[数字对象标识符（DOI）：]#get("doi")],size:9pt)}


  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else{[（#n.last()）]}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading:set align(left)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}

  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if present(slot("body")){slot("body")}
  if present(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not meta.is_blind and present(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  // The journal requires citation notes, no automatically generated bibliography.
  if present(slot("bib_manual")){heading(numbering:none)[补充文献];slot("bib_manual")}
  if present(get("ai_statement")){line-item([#strong[人工智能使用声明：]#get("ai_statement")])}
  if not meta.is_blind{
    for (k,l) in (("received_date","收稿日期："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")){
      if present(get(k)){line-item([#strong[#l]#get(k)])}
    }
  }
  if present(get("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    if present(get("title_en")){line-item(get("title_en"),size:14pt,font:latin-serif,weight:"bold",position:center,stick:true)}
    if authors.len()>0{
      line-item(byline(en:true),font:latin-serif,position:center,stick:true)
      if present(institute(en:true)){line-item(institute(en:true),font:latin-serif,position:center)}
    }
    if present(slot("abstract-en")){line-item([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,stick:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{line-item([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:9pt)}
  }
}
