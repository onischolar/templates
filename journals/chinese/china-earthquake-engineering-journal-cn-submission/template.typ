#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let links=authors.map(a=>a.affiliation_list).flatten()
  let units=links.map(a=>a.name).filter(has).dedup()
  let english-unit(u)={
    let a=links.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none{none}else{a.name_en}
  }
  let person(a,en:false)={
    let name=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-lines(en:false)=units.enumerate().filter(((i,u))=>not en or has(english-unit(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{english-unit(u)}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:1.25in,y:1in),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.1pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:22pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>person(a)).join("，"),font:zh-kai,size:12pt,pos:center,below:7pt)}
  if units.len()>0{row([（#unit-lines()）],size:10.5pt,pos:center,below:12pt)}
  if has(s("abstract")){row([#strong[摘　要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#text(font:zh-strong)[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#text(font:zh-strong)[文献标识码：]#p("document_code")]}],size:9pt)
  }
  if has(p("article_number")){row([#text(font:zh-strong)[文章编号：]#p("article_number")],size:9pt)}
  if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,below:10pt,sticky:true)}
  let ens=authors.filter(a=>has(a.at("name_en",default:none)))
  if ens.len()>0{row(ens.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:10.5pt,pos:left)}
  if units.any(u=>has(english-unit(u))){row([(#unit-lines(en:true))],font:latin-serif,size:9pt,pos:left,below:5.1pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if signed and ("funding","author_bio","correspondence").any(k=>has(p(k))){
    let note-content={
      line(length:40mm,stroke:.5pt)
      for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者")){
        if has(p(k)){row([#l：#p(k)],size:9pt,below:3pt)}
      }
    }
    place(bottom,float:true,clearance:8pt,note-content)
  }
  // The network-first sample starts the section sequence at zero.
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    numbering("1.1.1",nums.first()-1,..nums.slice(1))
  },supplement:[节])
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.1pt,below:5.1pt)
  set table(stroke:(_,y)=>if y==0{(top:1pt,bottom:0.5pt)},align:left+top)
  show table: it => align(center,block(breakable:true,stroke:(bottom:1pt),it))
  show table:set text(font:zh-serif,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt)
  s("body")
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
  if has(s("appendix")){
    let appendix-content = s("appendix")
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
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献 (References)：],font:zh-strong,size:9pt,pos:left,above:9pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
}
