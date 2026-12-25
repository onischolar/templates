#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let star=not meta.is_blind and g("title_note")!=""
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,x:27mm))
  let running=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),align(center,text([复旦大学经济学院#if g("year")!=""{[ #g("year") 年]} 本科生毕业论文],font:zh-serif,size:9pt)))
  let folio=fmt=>context align(center,text(counter(page).display(fmt),font:latin-serif,size:9pt))
  let centered(body,size:16pt,font:zh-serif,bold:true)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let note-mark(n)=context{
    let notes=query(footnote)
    let anchor=notes.find(f=>counter(footnote).at(f.location()).first()==n)
    let page=if anchor==none{here().page()}else{anchor.location().page()}
    let same=notes.filter(f=>f.location().page()==page and (not star or counter(footnote).at(f.location()).first()!=1))
    let pos=same.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("①",if pos==none{n}else{pos+1})
  }
  let continued=(page,last)=>if page>0{context{
    let tab=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if tab!=none and tab.caption!=none{
      let n=numbering(tab.numbering,..tab.counter.at(tab.location()))
      align(center,block(width:100%,{
        set text(font:zh-serif,size:10.5pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false)
        [#tab.supplement #n（续）#h(1em)#tab.caption.body]
        v(6pt)
      }))
    }else{[（续表）]}
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    if p.above{p.words;p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(above:3pt,width:100%,align(left,text(p.note,size:9pt,font:zh-serif)))}
    p.footnotes
  })
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  set document(title:meta.title,author:names)
  set footnote(numbering:note-mark)
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set page(..sheet,header:running,header-ascent:10mm,footer:none,numbering:none)
  centered([#meta.title#if star{footnote(numbering:"*",g("title_note"))}],size:16pt)
  if not meta.is_blind and names.len()>0{
    v(12pt)
    centered([经济学院 #names.first()],size:12pt,font:zh-kai,bold:false)
  }
  if not meta.is_blind and g("supervisor")!=""{centered([指导教师 #g("supervisor")],size:12pt,font:zh-kai,bold:false)}
  if has("abstract"){
    v(14pt)
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:13.5pt,spacing:13.5pt)
    [#text([内容提要：],font:zh-serif,weight:"bold")#s("abstract")]
    if meta.keywords_list.len()>0{parbreak();[#text([关 键 词：],font:zh-serif,weight:"bold")#meta.keywords_list.join("　")]}
  }
  if g("clc")!=""{text([#strong[中图分类号：]#g("clc")],size:10.5pt,font:zh-serif)}
  if g("title_en")!=""{v(22pt);centered(g("title_en"),size:14pt,font:latin-serif)}
  if has("abstract-en"){
    set text(font:latin-serif,size:10.5pt,lang:"en")
    set par(first-line-indent:(amount:1.5em,all:true),leading:13.5pt,spacing:13.5pt)
    [#strong[Abstract: ]#s("abstract-en")]
    if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
  }
  if g("jel")!=""{text([#strong[JEL: ]#g("jel")],font:latin-serif,size:10.5pt)}
  let body=slots.body
  let kids=body.at("children",default:(body,)).filter(x=>x!=none)
  if kids.any(x=>x.func()==heading){
    pagebreak(weak:true)
    set page(..sheet,header:running,header-ascent:10mm,footer:folio("I"),footer-descent:10mm,numbering:"I")
    counter(page).update(1)
    centered([目　录],size:16pt)
    v(18pt)
    show outline.entry:set text(font:zh-serif,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    outline(title:none,depth:2,indent:0pt)
    pagebreak(weak:true)
  }
  set page(..sheet,header:running,header-ascent:10mm,footer:folio("1"),footer-descent:10mm,numbering:"1")
  if body not in (none,[]) or has("bibliography") or has("appendix"){counter(page).update(1)}
  set heading(numbering:(..ns)=>{
    let x=ns.pos()
    let n=x.last()
    if x.len()==1{[#numbering("一",n)、]}
    else if x.len()==2{numbering("（一）",n)}
    else if x.len()==3{[#n．]}
    else{numbering("（1）",n)}
  })
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>{
    set text(font:zh-serif,size:14pt,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:0pt)
    block(width:100%,sticky:true,above:24pt,below:24pt,align(center,it))
  }
  show heading.where(level:2):it=>{
    set text(font:zh-serif,size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:12pt,spacing:0pt,justify:false)
    block(width:100%,sticky:true,above:12pt,below:12pt,pad(left:2em,it))
  }
  let run-head(it)=context{
    let n=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    [#n#it.body#h(.5em)]
  }
  show heading.where(level:3):run-head
  show heading.where(level:4):run-head
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set block(above:0pt,below:6pt,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:(x:5pt,y:4pt),align:center+horizon)
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:24pt,below:24pt)
  oni-run-in-headings(body,levels:(3,4))
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    let app-number(n)=numbering("A1",counter(heading).get().first(),n)
    set heading(numbering:(..ns)=>{let x=ns.pos();if x.len()==1{[附录 #numbering("A",x.first())]}else{numbering("A.1",..x)}})
    show figure.where(kind:table):set figure(supplement:[附表],numbering:app-number)
    show figure.where(kind:image):set figure(supplement:[附图],numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    let started=false
    for x in s("appendix").at("children",default:(s("appendix"),)).filter(x=>x!=none){
      if x.func()==heading and x.at("depth",default:1)==1{
        if started{pagebreak(weak:true)}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        started=true
      }
      x
    }
  }
  if has("bibliography"){
    pagebreak(weak:true)
    heading([参考文献],numbering:none,outlined:true)
    set text(font:zh-serif,size:10.5pt)
    let original=g("style") in ("",none,"https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%8F%E6%B5%8E%E5%AD%A6%EF%BC%88%E5%AD%A3%E5%88%8A%EF%BC%89/%E7%BB%8F%E6%B5%8E%E5%AD%A6%EF%BC%88%E5%AD%A3%E5%88%8A%EF%BC%89.csl")
    if original{
      set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:true)
      s("bib_manual")
      let entries=slots.bib_entries.sorted(key:e=>(if e.lang=="zh"{0}else{1},e.at("order",default:e.index)))
      let numbered=entries.enumerate().map(((i,e))=>(..e,label:text("["+str(i+1)+"]")))
      for (i,e) in numbered.enumerate(){
        oni-bib-default(mode:"hanging",entries:(e,),hanging-indent:if i < 9{2em}else{1.5em},leading:9.5pt,entry-spacing:9.5pt)
      }
    }else{render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)}
  }
  if not meta.is_blind and has("acknowledgements"){
    pagebreak(weak:true)
    heading([后　记],numbering:none,outlined:true)
    s("acknowledgements")
  }
}
