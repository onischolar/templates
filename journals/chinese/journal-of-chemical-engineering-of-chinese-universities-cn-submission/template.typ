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
  let units=links.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let found=links.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if found==none{none}else{found.name_en}
  }
  let person(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#n#if units.len()>1 and ix.len()>0{super(ix.join(","))}]
  }
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u)}else{u}]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:26.5mm,bottom:25mm,x:24.7mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.57pt,spacing:6.57pt,justify:true)
  let row(c,size:10pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6.57pt,leading:6.57pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,size:14pt,font:zh-strong,weight:"bold",pos:center,below:10pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>person(a)).join("，"),font:zh-kai,pos:center,below:7pt)}
  if units.len()>0{row([（#unit-list()）],font:zh-kai,pos:center,below:10pt)}
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],size:8pt,leading:5pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:8pt,leading:5pt)}
  if has(p("clc")) or has(p("document_code")){row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(3em) #if has(p("document_code")){[#strong[文献标志码：]#p("document_code")]}],size:8pt,leading:5pt)}
  if has(p("title_en")){row(p("title_en"),size:12pt,font:latin-serif,weight:"bold",pos:center,above:7pt,below:10pt,sticky:true)}
  let ens=authors.filter(a=>has(a.at("name_en",default:none)))
  if ens.len()>0{row(ens.map(a=>person(a,en:true)).join(", "),font:latin-serif,pos:center)}
  if units.any(u=>has(unit-en(u))){row([(#unit-list(en:true))],font:latin-serif,pos:center,below:10pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if signed and ("funding","author_bio","correspondence").any(k=>has(p(k))){
    let note-content={
      line(length:38mm,stroke:.5pt)
      for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("correspondence","通讯联系人")){
        if has(p(k)){row([#l：#p(k)],size:6.5pt,leading:3.5pt,below:3pt)}
      }
    }
    place(bottom,float:true,clearance:8pt,note-content)
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6.57pt,below:6.57pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:7.5pt)
  show figure.caption.where(position:top):set text(font:zh-strong,size:8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6.57pt,below:6.57pt)
  set table(align:left+top)
  show table:set text(font:latin-serif,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:6.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt)
  s("body")
  if signed and has(s("acknowledgements")){row([致谢],font:zh-strong,weight:"bold",sticky:true);s("acknowledgements")}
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
  if has(s("symbols")){
    row([符号说明：],font:zh-strong,weight:"bold",sticky:true)
    {
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:4pt)
      s("symbols")
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-strong,weight:"bold",above:6.57pt,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:4pt,hanging-indent:2em)
  }
}
