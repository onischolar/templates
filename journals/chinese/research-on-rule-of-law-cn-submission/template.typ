#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let ok(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let writers=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:writers.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:28%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let band(c,size:11pt,font:zh-serif,w:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  let institutions=writers.map(a=>a.at("affiliation_list",default:())).flatten().map(x=>x.name).filter(ok).dedup()
  let author-details=()
  if institutions.len()>0{author-details.push(institutions.join("；"))}
  if not meta.is_blind{
    for(k,l) in (("author_bio","作者简介："),("funding","基金项目："),("contact_address","联系方式："),("corresponding_info","通信作者：")){
      if ok(field(k)){author-details.push([#l#field(k)])}
    }
  }
  band(meta.title,font:zh-strong,size:22pt,w:"bold",pos:center,after:12pt,keep:true)
  if ok(field("subtitle")){band([——#field("subtitle")],size:15pt,pos:center,keep:true)}
  if writers.len()>0{band([#writers.map(a=>a.name).join("　")#if author-details.len()>0{super(text("*"))}],font:zh-kai,size:14pt,pos:center,after:10pt)}
  if ok(slot("abstract")){band([#strong[摘　要：]#slot("abstract")],keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{band([#strong[关键词：]#meta.keywords_list.join("；")],after:12pt)}
  if author-details.len()>0{
    let note=block(width:100%,{
      line(length:30%,stroke:.5pt)
      band([#text("*") #author-details.join("；")],size:9pt,after:2pt)
    })
    context{if measure(note,width:158mm).height < 48mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
  }
  set heading(numbering:(..n)=>{
    let a=n.pos().last()
    if n.pos().len()==1{numbering("一、",a)}
    else if n.pos().len()==2{[（#numbering("一",a)）]}
    else if n.pos().len()==3{numbering("1.",a)}
    else{[(#a)]}
  })
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if ok(slot("body")){slot("body")}
  if ok(slot("appendix")){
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
  if not meta.is_blind and ok(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if ok(slot("bib_manual")){band([补充参考文献],font:zh-strong,keep:true);slot("bib_manual")}
  if ok(field("title_en")) or ok(slot("abstract-en")) or meta.keywords_en_list.len()>0 or writers.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    if ok(field("title_en")){band(field("title_en"),size:14pt,font:latin-serif,w:"bold",pos:center,keep:true)}
    if writers.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){band(writers.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,pos:center,keep:true)}
    if ok(slot("abstract-en")){band([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{band([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
