#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(), "")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {[ , ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 { [#(i+1). ] }#if en {enunit(u).name_en}else{u.name}
  ]).join([；])
  let row(c,font:zh-serif,size:10.5pt,pos:left,inset:0pt,above:2pt,below:2pt,bold:false)=block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set par(first-line-indent:0pt,leading:calc.max(3pt,15pt-size),justify:pos==left)
      align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:595.35pt,height:808pt,margin:(left:65.75pt,right:65.75pt,top:85.05pt,bottom:70.9pt),
    numbering:"1",number-align:center+bottom,footer-descent:25%,
    header:context {if counter(page).get().first()>1 {line(length:100%,stroke:.5pt)}})
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt)
  let notes=if named {
    let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，E-mail：#a.email])
    (
      if has(g("funding")) {[基金项目：#g("funding")]}else{none},
      if has(g("author_bio")) {[第一作者：#g("author_bio")]}else{none},
      if has(g("corresponding_details")) {[通信作者：#g("corresponding_details")]}
      else if corr.len()>0 {[通信作者：#corr.join([；])]}else{none},
    ).filter(has)
  }else{()}
  row([#meta.title#if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()))}],font:zh-strong,size:16pt,pos:center,bold:true,above:8pt,below:9pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(names(),font:zh-kai,size:11pt,pos:center)}
  if units.len()>0 {row([（#addresses()）],size:9pt,pos:center)}
  if has(s("abstract")) {row([#text(font:zh-strong)[摘　要：]#s("abstract")],inset:21pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],inset:21pt)}
  if (g("classification"),g("document_code"),g("received_date")).any(has) {
    row(
      (if has(g("classification")) {[#strong[中图分类号：]#g("classification")]}else{none},
       if has(g("document_code")) {[#strong[文献标识码：]#g("document_code")]}else{none},
       if has(g("received_date")) {[#strong[收稿日期：]#g("received_date")]}else{none}).filter(has).join(h(1.4em)),
      inset:21pt,size:9pt
    )
  }
  if has(g("doi")) or has(g("article_number")) {
    row((if has(g("doi")) {[DOI：#g("doi")]}else{none},
      if has(g("article_number")) {[文章编号：#g("article_number")]}else{none}).filter(has).join(h(1.4em)),inset:21pt,size:9pt)
  }
  if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:16pt,pos:center,bold:true,above:14pt,below:8pt)}
  if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,pos:center)}
  if units.any(u=>enunit(u)!=none) {row([(#addresses(en:true))],font:latin-serif,size:9pt,pos:center)}
  if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,inset:21pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join(", ")],font:latin-serif,inset:21pt)}
  v(7pt)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show heading:set block(sticky:true,above:7pt,below:5.5pt)
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt)
  show figure:set block(above:7pt,below:7pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  slots.body
  if has(s("appendix")) {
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
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if tr.len()>0 and slots.bib_entries.len()>0 {
      let items=slots.bib_entries.map(e=>{
        let v=tr.find(x=>x.first()==e.key)
        if e.lang=="zh" and v!=none {e.insert("body",[#text(v.last(),font:latin-serif) #text[（#e.body）]])}
        e
      })
      set text(size:9pt)
      render-bib(s("bib_manual"),size:9pt,leading:4pt)
      oni-bib-default(entries:items,leading:4pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:4pt)}
  }
}
