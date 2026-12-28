#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let centerline(body,font:zh-serif,size:12pt,weight:"regular",after:7pt,stick:true)=block(width:100%,above:0pt,below:after,sticky:stick,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,body)
  })
  let paragraph(label,body,english:false)=block(width:100%,above:0pt,below:6pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  // The editorial instructions require all identity details on a separate page.
  let identity=authors.len()>0 or ("author_bio","funding","corresponding_info","contact_address").any(k=>has(field(k)))
  if not meta.is_blind and identity{
    centerline([作者信息],font:zh-strong,size:18pt,weight:"bold",after:15pt)
    centerline(meta.title,font:zh-strong,size:16pt,weight:"bold",after:8pt)
    if has(field("title_en")){centerline(field("title_en"),font:latin-serif,size:14pt,weight:"bold",after:10pt)}
    for (i,a) in authors.enumerate(){
      block(width:100%,above:6pt,below:6pt,{
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
        text(font:zh-strong,weight:"bold")[作者 #(i+1)：]
        a.name
        let eng=a.at("name_en",default:"")
        if has(eng){[ （#eng）]}
        for unit in a.at("affiliation_list",default:()){
          if has(unit.name){linebreak();[单位：#unit.name]}
          if has(unit.at("name_en",default:"")){linebreak();[Affiliation: #unit.name_en]}
        }
      })
    }
    for (k,label) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","通讯地址："),("received_date","收稿日期：")){
      if has(field(k)){
        block(width:100%,above:5pt,{
          set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
          text(font:zh-strong,weight:"bold",label)
          field(k)
        })
      }
    }
    pagebreak()
  }
  set footnote.entry(separator:line(length:36%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  centerline(meta.title,font:zh-strong,size:18pt,weight:"bold",after:10pt)
  if has(content("abstract")){paragraph("摘　要：",content("abstract"))}
  if meta.keywords_list.len()>0{paragraph("关键词：",meta.keywords_list.join("；"))}
  let mark=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){
    if has(field(k)){mark.push([#label#field(k)])}
  }
  if mark.len()>0{paragraph("",mark.join(h(1.5em)))}
  if has(field("doi")){paragraph("DOI: ",field("doi"),english:true)}
  if has(field("title_en")){centerline(field("title_en"),font:latin-serif,size:14pt,weight:"bold",after:7pt)}
  if has(content("abstract-en")){paragraph("Abstract: ",content("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{paragraph("Key words: ",meta.keywords_en_list.join("; "),english:true)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let last=n.last()
      if n.len()==1{numbering("一、",last)}
      else if n.len()==2{[(#numbering("一",last))]}
      else if n.len()==3{[#last.]}else if n.len()==4{[(#last)]}else{numbering("①",last)}
    }
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures
  set math.equation(numbering:"(1)",number-align:end)
  if has(content("body")){content("body")}
  if has(content("appendix")){
    let appendix-content = content("appendix")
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
  if not meta.is_blind and has(content("acknowledgements")){heading(numbering:none)[致谢];content("acknowledgements")}
  if has(content("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(content("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
