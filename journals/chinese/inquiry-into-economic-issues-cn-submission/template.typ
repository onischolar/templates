#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let fs=10.29pt
  let pitch=15.9pt
  let lead=pitch - fs
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:73.8pt,top:87pt,bottom:77pt),numbering:"1",
    number-align:right+bottom)
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let sec(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:sec)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    let sz=if h.level==1{11.84pt}else{fs}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:if h.level==1{zh-sans}else{zh-kai},size:sz,[#n#if h.numbering!=none and h.numbering!=sec {[ ]}#h.body])))
    })
  }
  let all-units=authors.map(a=>a.affiliation_list.map(u=>u.name).filter(x=>x not in ("",none))).flatten().dedup()
  let name-line(en:false)=authors.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if n not in ("",none){
      if en{n}else{
        let marks=a.affiliation_list.map(x=>all-units.position(u=>u==x.name))
          .filter(x=>x!=none).map(x=>str(x+1)).dedup()
        [#n#if all-units.len()>1 and marks.len()>0{super(marks.join(","))}]
      }
    }
  }).filter(x=>x!=none).join(if en{", "}else{"，"})
  let unit-line=if all-units.len()>0{
    [（#all-units.enumerate().map(((i,u))=>if all-units.len()>1{[#(i+1). #u]}else{u}).join("；")）]
  }else{[]}
  let bios=if g("author_bio")!=""{g("author_bio")}else{
    authors.map(a=>{
      let u=a.affiliation_list.map(x=>x.name).filter(x=>x not in ("",none)).dedup()
      [#a.name#if u.len()>0{[，#u.join("；")]}]
    }).join("；")
  }
  let notes=if meta.is_blind{()}else{
    (if bios not in ("",none,[]){[#text(font:zh-sans)[作者简介：]#bios]},
    if g("funding")!=""{[#text(font:zh-sans)[基金项目：]#g("funding")]},
    if g("corresponding_author")!=""{[#text(font:zh-sans)[通讯作者：]#g("corresponding_author")]},
    if has("acknowledgements"){[#text(font:zh-sans)[致谢：]#s("acknowledgements")]}).filter(x=>x!=none)
  }
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:2pt,clearance:9pt)
  show footnote.entry:set text(font:zh-kai,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
  let full(c,font:zh-serif,size:fs,weight:"regular",where:left,gap:lead,stick:false)=block(
    width:100%,above:gap,below:gap,sticky:stick,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - size),spacing:lead,justify:where==left)
      c
    }))
  full([#meta.title#if notes.len()>0{footnote(numbering:_=>if g("funding")!=""{"*"}else{[]},notes.join(linebreak()))}],
    size:22.5pt,weight:"bold",where:center,gap:16pt,stick:true)
  counter(footnote).update(0)
  if authors.len()>0{
    full(name-line(),font:zh-kai,size:13.68pt,where:center,gap:13pt,stick:true)
    if unit-line!=[]{full(unit-line,font:zh-kai,where:center,gap:12pt,stick:true)}
  }
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!=""{
    block(width:100%,above:10pt,below:pitch,pad(x:21pt,{
      set text(font:zh-fangsong,size:fs,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
      if has("abstract"){[#text(font:zh-sans)[摘　要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")];parbreak()}
      if g("classification")!=""{[#text(font:zh-sans)[中图分类号：]#g("classification")]}
      if g("classification")!="" and g("document_code")!=""{h(1em)}
      if g("document_code")!=""{[#text(font:zh-sans)[文献标识码：]#g("document_code")]}
    }))
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.7em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:lead,below:lead)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){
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
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans)[参考文献：])
    set text(font:zh-kai)
    render-bib(s("bibliography"),size:fs,leading:lead,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center,gap:pitch,stick:true)}
    let a=name-line(en:true)
    if a not in ([],none,""){full(a,font:latin-serif,size:11pt,weight:"bold",where:center,stick:true)}
    if has("abstract-en"){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
