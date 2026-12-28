#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show footnote.entry: it=>[]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:.85em,bottom-edge:.15em)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let center-line(body,size:12pt,font:zh-serif,weight:"regular",after:9pt)=block(width:100%,above:0pt,below:after,sticky:true,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,body)
  })
  center-line(meta.title,size:18pt,font:zh-strong,weight:"bold",after:12pt)
  if people.len()>0{center-line(people.map(a=>a.name).join("　"),size:12pt,font:zh-kai)}
  // Literary research articles often omit abstracts; supplied abstracts are retained for submission.
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:6pt,{
    set text(font:if en{latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,justify:true,leading:5.25pt,spacing:5.25pt)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  if has(part("abstract")){summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  if has(val("title_en")){center-line(val("title_en"),size:14pt,font:latin-serif,weight:"bold")}
  if has(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  let hnumber(..args)={
    let n=args.pos()
    if n.len()==1{numbering("一",n.last())}
    else if n.len()==2{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:hnumber)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{
      link(it.target,it.element.body)
    }else{it}
  }
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  // Literary references and explanatory notes share one continuous circled endnote sequence.
  // Keep the native semantic footnotes; only change their visible placement.
  let end-label(n)=label("southern-note-"+str(n))
  let target-note(note,all)=all.find(n=>n.at("label",default:none)==note.body)
  let own-notes(all)=all.filter(n=>target-note(n,all)==none)
  show footnote: it=>context{
    let all=query(footnote)
    let items=own-notes(all)
    let target=target-note(it,all)
    let actual=if target!=none{target}else{it}
    let index=items.position(n=>n.location()==actual.location())+1
    link(end-label(index),super(numbering("①",index)))
  }
  if has(part("body")){part("body")}
  if has(part("appendix")){render-appendix(part("appendix"))}
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if not meta.is_blind{
    let details=()
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let english=a.at("name_en",default:"")
      details.push([#a.name#if has(english){[（#english）]}#if units.len()>0{[，#units.join("；")]}])
    }
    for (key,label) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","联系人："),("contact_address","通讯地址：")){
      if has(val(key)){details.push([#label#val(key)])}
    }
    if details.len()>0{
      block(width:100%,above:8pt,{
        set text(size:10.5pt,font:zh-kai)
        set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
        details.join(parbreak())
      })
    }
  }
  context{
    let items=own-notes(query(footnote))
    let manual=if emit-auto{[]}else{part("bib_manual")}
    if items.len()>0 or has(manual){
      heading(numbering:none)[【注释】]
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      if has(manual){manual;parbreak()}
      for (i,n) in items.enumerate(){
        let content=[#link(n.location(),numbering("①",i+1))#h(.4em)#n.body]
        [#block(width:100%,above:0pt,below:5.25pt,content)#end-label(i+1)]
      }
    }
  }
  if emit-auto{parbreak();slots.at("bibliography",default:none)}
}
