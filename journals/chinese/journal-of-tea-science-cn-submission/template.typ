#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(
    translated:(image:[Fig.],table:[Table]),
    layout:parts=>{
      let note=if parts.note!=none{
        block(width:100%,above:3pt,below:3pt,align(left,text(size:7.5pt,parts.note)))
      }
      if parts.kind==image{
        parts.body
        note
        parts.captions
      }else{
        parts.words
        parts.captions
        parts.body
        note
      }
      parts.footnotes
    }
  )
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let no(u)=str(units.position(v=>v==u)+1)
  let trans(u)=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or trans(u)!=none)).dedup().map(no)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let lines=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if lines.len()>0{lines.join(if en{[; ]}else{[；]})}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",tracking:.3pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let row(c,at:left,size:10.5pt,font:zh-serif,bold:false,gap:6.5pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,17pt-size),spacing:6.5pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:18pt,font:zh-strong,bold:true,gap:13pt,sticky:true)
  if authors.len()>0{
    row(names(),at:center,size:12pt,sticky:true)
    row(addresses(),at:center,size:9pt,sticky:true)
  }
  if has(s("abstract")){row([#strong[摘 要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]}],size:9pt)
  }
  row(p("title_en"),at:center,size:14pt,font:latin-serif,bold:true,gap:13pt,sticky:true)
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif,sticky:true)
    row(addresses(en:true),at:center,size:9pt,font:latin-serif,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading:set block(above:6.5pt,below:6.5pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(width:100%,above:6.5pt,below:6.5pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:cap=>strong(cap)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:2pt))
  show table.cell:set text(size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    block(sticky:true,row(strong[参考文献：]))
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)}
  }
  if not meta.is_blind{
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")],size:9pt)}
    if has(p("funding")){row([#strong[基金项目：]#p("funding")],size:9pt)}
    if has(p("correspondence")){row([#strong[通信作者：]#p("correspondence")],size:9pt)}
    if has(p("address")){row([#strong[通信地址：]#p("address")],size:9pt)}
    if has(p("phone")){row([#strong[联系电话：]#p("phone")],size:9pt)}
    let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")
    let e=if has(p("email")){p("email")}else{mails}
    if has(e){row([#strong[E-mail：]#e],size:9pt)}
  }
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
}
