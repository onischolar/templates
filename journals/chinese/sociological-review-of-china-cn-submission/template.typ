#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=19pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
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
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:zh-kai,size:if h.level==1{13pt}else{size},[#n#h.body])))
    })
  }
  let bios=if g("author_bio")!=""{g("author_bio")}else{
    authors.map(a=>{
      let units=a.affiliation_list.map(u=>u.name).filter(v=>v not in (none,"")).dedup()
      [#a.name#if units.len()>0{[，#units.join("；")]}]
    }).join("；")
  }
  let notes=if meta.is_blind{()}else{
    (if bios not in ("",[],none){[#text(font:zh-sans)[作者简介：]#bios]},
    if g("funding")!=""{[#text(font:zh-sans)[基金项目：]#g("funding")]},
    if has("acknowledgements"){[#text(font:zh-sans)[致谢：]#s("acknowledgements")]}).filter(x=>x!=none)
  }
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,stick:false)=block(
    width:100%,above:gap,below:gap,sticky:stick,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  full([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],
    fs:22pt,where:center,gap:18pt,stick:true)
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,fs:12pt,where:center,gap:pitch)}
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:lead,below:pitch,pad(x:4mm,{
      set text(font:zh-kai,size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
      if has("abstract"){[#text(font:zh-sans)[内容提要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")]}
    }))
  }
  show quote.where(block:true):q=>block(width:100%,above:lead,below:lead,pad(x:2em,{
    set text(font:zh-kai,size:size)
    q.body
  }))
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:lead,below:lead)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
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
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:10pt)[参考文献：])
    render-bib(s("bibliography"),size:9pt,leading:5pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:14pt,weight:"bold",where:center,gap:pitch,stick:true)}
    let a=authors.map(a=>a.at("name_en",default:"")).filter(x=>x not in (none,""))
    if a.len()>0{full(a.join(", "),font:latin-serif,fs:11pt,weight:"bold",where:center,stick:true)}
    if has("abstract-en"){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
