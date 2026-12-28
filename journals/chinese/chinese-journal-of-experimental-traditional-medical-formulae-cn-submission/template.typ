#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflict","anonymous_conflict"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let display-name(a,en:false)=a.at(if en{"name_en"}else{"name"},default:"")
  let names(en:false)=authors.map(a=>{
    let name=display-name(a,en:en)
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(idx)
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}#if a.name==get("corresponding_name") and ok(get("corresponding_name")){super("*")}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let entries=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if entries.len()>0{[(#entries.join([; ]))]}
  }
  let row(c,fs:10.5pt,pitch:12.6pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let pair(label,k,en:false)=if named and ok(get(k)){row([#text(font:if en{latin-serif}else{zh-serif})[#label] #get(k)],fs:10.5pt,pitch:12.6pt,font:if en{latin-serif}else{zh-serif})}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:18mm,numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:10.5pt,pitch:12.6pt,font:zh-serif,weight:"bold",at:center,below:10.5pt)
    row(names(),fs:10.5pt,pitch:12.6pt,font:zh-serif,at:center)
    for u in units{row([#if units.len()>1{[#idx(u). ]}#u],fs:10.5pt,pitch:12.6pt,font:zh-serif,at:center)}
    if ok(sl("abstract")){row([#h(21pt)#text(font:zh-serif,size:10.5pt)[摘要：]#sl("abstract")],fs:10.5pt,pitch:12.6pt,font:zh-serif,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#h(21pt)#text(font:zh-serif,size:10.5pt)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:12.6pt,font:zh-serif)}
    if ok(get("classification")) or ok(get("document_code")){row([#if ok(get("classification")){[中图分类号：#get("classification")]} #if ok(get("document_code")){[文献标识码：#get("document_code")]}])}
    row(get("title_en"),fs:10.5pt,pitch:12.6pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
    row(names(en:true),fs:10.5pt,pitch:12.6pt,font:latin-serif,at:center)
    for u in units{let tr=translated(u);if tr!=none{row([#if units.len()>1{[#idx(u). ]}#tr.name_en],fs:10.5pt,pitch:12.6pt,font:latin-serif,at:center)}}
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:12.6pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:12.6pt,font:latin-serif,below:16.8pt)}
  }
  let notes()={
    if named{
      pair([\[收稿日期\] ],"received_date")
      pair([\[基金项目\] ],"funding")
      pair([\[第一作者\] ],"author_bio")
      pair([\[通信作者\] ],"correspondence")
    }
  }
  let body=sl("body")
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading:set block(sticky:true,above:5pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  set figure.caption(separator:h(.5em))
  set table(align:center+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show:oni-caption-en-above
  notes()
  front()
  v(10.5pt)
  body
  if ok(sl("appendix")){
    let appendix-content = sl("appendix")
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
  if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(get("ethics")){row([#strong[伦理声明：]#get("ethics")])}
  if ok(get("conflict")){row([#strong[利益冲突：]#get("conflict")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],weight:"bold",above:10.5pt))
    render-bib(sl("bibliography"),size:10.5pt,leading:2.1pt)
  }
}
