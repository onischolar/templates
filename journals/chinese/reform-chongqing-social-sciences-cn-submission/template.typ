#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=16.5pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:27mm,top:27mm,bottom:26mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..ns)={
    let p=ns.pos()
    let n=p.last()
    if p.len()==1{numbering("一、",n)}
    else if p.len()==2{numbering("（一）",n)}
    else if p.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  }
  set heading(numbering:nfmt)
  show heading:hd=>context{
    let n=if hd.numbering==none or (hd.numbering==nfmt and hd.body in ([引言],[结语])){[]}else{
      let counts=counter(heading).at(hd.location())
      let heads=query(heading.where(level:1)).filter(h=>h.numbering!=none)
      if hd.numbering==nfmt and counts.len()>0 and heads.len()>0 and heads.first().body==[引言]{counts.at(0)=calc.max(1,counts.first()-1)}
      numbering(hd.numbering,..counts)
    }
    block(width:100%,sticky:true,above:pitch,below:lead,align(left,{
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
      text(font:if hd.level==1{zh-sans}else{zh-serif},size:size,weight:"regular",[#h(2em)#n#hd.body])
    }))
  }
  let is-meta(f)=repr(f.body).contains("基金项目：") or repr(f.body).contains("作者简介：") or repr(f.body).contains("联系方式：")
  let foot=counter(footnote)
  set footnote.entry(separator:align(right,line(length:38%,stroke:.4pt)),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-fangsong,size:9.32pt,top-edge:9.32pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote.entry:e=>if is-meta(e.note){e}else{align(right,block(width:55%,align(left,e)))}
  let full(c,font:zh-serif,size:size,weight:"regular",where:center,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let units=authors.map(a=>{
    let entries=a.affiliation_list.map(u=>u.name).filter(x=>x not in (none,"")).dedup()
    if entries.len()>0{[#a.name，#entries.join("；")]}
  }).filter(x=>x!=none)
  let biography=(units.join("；"),g("author_bio")).filter(x=>x not in (none,[],"")).join("；")
  let notes=if meta.is_blind{()}else{(
    if g("funding")!=""{[#text(font:zh-sans)[基金项目：]#g("funding")]},
    if biography not in (none,[],""){[#text(font:zh-sans)[作者简介：]#biography]},
    if g("contact")!=""{[#text(font:zh-sans)[联系方式：]#g("contact")]},
  ).filter(x=>x!=none)}
  full(meta.title,font:zh-sans,size:25pt,gap:16pt)
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-fangsong,size:13.83pt,gap:10pt)}
  if notes.len()>0{
    footnote(numbering:n=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!=""{
    line(length:100%,stroke:.5pt)
    pad(x:20pt,top:5pt,bottom:5pt,{
      set text(font:zh-fangsong,size:9.32pt,top-edge:9.32pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6.18pt,spacing:6.18pt,justify:true)
      if has("abstract"){[#text(font:zh-sans)[摘　要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")];parbreak()}
      if g("classification")!=""{[#text(font:zh-sans)[中图分类号：]#g("classification")];h(1em)}
      if g("document_code")!=""{[#text(font:zh-sans)[文献标识码：]#g("document_code")]}
    })
    line(length:100%,stroke:.5pt)
    v(pitch)
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:9.32pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(size:9.32pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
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
  if not meta.is_blind and has("acknowledgements"){full([致谢：#s("acknowledgements")],where:left)}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:size)[参考文献：])
    render-bib(s("bibliography"),size:9.32pt,leading:6.18pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:13.83pt,weight:"bold",gap:pitch)}
    let en=authors.map(a=>a.at("name_en",default:"")).filter(x=>x not in (none,""))
    if en.len()>0{full(en.join("　"),font:latin-serif)}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,where:left)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,where:left)}
  }
}
