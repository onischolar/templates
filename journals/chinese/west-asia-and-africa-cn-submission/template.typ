#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%BD%93%E4%BB%A3%E4%BA%9A%E5%A4%AA/%E5%BD%93%E4%BB%A3%E4%BA%9A%E5%A4%AA.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let enunits=all.map(u=>u.at("name_en",default:"")).filter(has).dedup()
  let names=authors.map(a=>a.name).filter(has).join("　")
  let enn=authors.map(a=>a.at("name_en",default:"")).filter(has).join(", ")
  let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:7pt,below:7pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:(amount:indent,all:true),leading:7pt,spacing:7pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n>20 and n<=35{str.from-unicode(0x3251+n - 21)}else if n>35 and n<=50{str.from-unicode(0x32b1+n - 36)}else{numbering("(1)",n)}
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1em,leading:3.5pt,spacing:3.5pt,justify:true)
  row([#meta.title#if not meta.is_blind and has(p("funding")){[#footnote(numbering:_=>[\*],p("funding")) <waa-funding-note>]}],size:18pt,font:zh-serif,bold:true,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,font:zh-serif,a:center,sticky:true)}
  row(names,size:12pt,font:zh-kai,a:center,sticky:true)
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[内容提要]#h(1em)#s("abstract")],font:zh-fangsong,indent:2em)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")],font:zh-fangsong,indent:2em)}
  if not meta.is_blind and (has(p("author_bio")) or units.len()>0 or has(p("contact")) or mails.len()>0){
    let bio=if has(p("author_bio")){p("author_bio")}else{names}
    let detail=(if has(bio){bio},if units.len()>0{units.join("；")},if has(p("contact")){p("contact")},if mails.len()>0{[E-mail: #mails.join("; ")]}).filter(has)
    row([#text(font:zh-strong,weight:"bold")[作者简介]#h(1em)#detail.join("　")],font:zh-fangsong,indent:2em)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:it=>{
    if it.level==1 and it.body in ([引言],[前言]){counter(heading).update(0)}
    else{block(width:100%,above:7pt,below:7pt,sticky:true,align(if it.level==1{center}else{left},[
      #if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
      #it.body
    ]))}
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if emit-auto or has(s("bib_manual")) or (meta.at("reference_list",default:"no")=="yes" and has(s("bibliography"))){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    render-bib(if emit-auto{s("bibliography")}else if has(s("bib_manual")){s("bib_manual")}else{s("bibliography")},size:9pt,leading:4.5pt,hanging-indent:2em)
  }
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:12pt,font:latin-serif,bold:true,sticky:true)}
  row(enn,font:latin-serif,size:10.5pt,sticky:true)
  if enunits.len()>0{row([(#enunits.join("; "))],font:latin-serif,size:9pt,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
