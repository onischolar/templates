#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:parts=>{
    let caption-align=if parts.kind==image{left}else{center}
    let captions=block(width:100%,sticky:parts.above,align(caption-align,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:.35em,align(left,text(size:.85em,parts.note)))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    if has(n){
      [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
    }
  }).filter(has).join(if en{", "}else{h(1em)})
  let addresses(en:false)={
    let known=units.filter(u=>not en or eng(u)!=none)
    let rows=known.map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{[(#rows.join("; "))]}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup().join("; ")
  let contact=if has(p("email")){p("email")}else{emails}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22.5mm,top:34mm,bottom:25mm),columns:2,numbering:"1",number-align:center)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5pt,spacing:5pt,justify:true)
  let line-row(c,size:10.5pt,font:zh-serif,bold:false,a:center,above:5pt,below:5pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(a,c)
    })
  }
  let front={
    line-row([·#p("article_type")·#if has(p("special_topic")){h(1em);p("special_topic")}],font:zh-kai,a:left,below:13pt)
    line-row(meta.title,size:17pt,font:zh-strong,bold:true,below:11pt)
    line-row(names(),font:zh-fangsong,size:10.5pt,below:7pt)
    line-row(addresses(),size:9pt,below:9pt)
    block(width:100%,inset:(x:8mm),{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
      if has(s("abstract")){[#strong[摘要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#strong[关键词：]#meta.keywords_list.join("；")]}
    })
    line-row(p("title_en"),font:latin-serif,size:14pt,bold:true,above:15pt,below:9pt)
    line-row(names(en:true),size:10.5pt,font:latin-serif,below:5pt)
    line-row(addresses(en:true),size:9pt,font:latin-serif,below:8pt)
    block(width:100%,inset:(x:8mm),{
      set text(font:latin-serif,size:10pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
      if has(s("abstract-en")){[#strong[Abstract: ]#s("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
    })
    v(8pt)
  }
  if has(s("body")){place(top,scope:"parent",float:true,front)}
  else{
    set page(columns:1)
    front
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if not meta.is_blind and (has(p("funding")) or has(p("corresponding_bio")) or has(contact)){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("funding")){[基金项目：#p("funding")];linebreak()}
      if has(p("corresponding_bio")) or has(contact){
        [\*通信联系人：#p("corresponding_bio")#if has(contact){[ E-mail: #contact]}]
      }
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.where(kind:image):it=>{
    show figure.caption:set align(left)
    it
  }
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){
    line-row([#strong[致谢]#h(1em)#s("acknowledgements")],a:left,size:9pt)
  }
  if has(s("bib_manual")) or has(s("bibliography")){
    line-row(strong[参考文献],font:zh-strong,a:left)
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:1em)}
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
