#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten()
  let keys=units.map(u=>u.name).dedup()
  let indexed=keys.len()>1
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in ("",none)).map(a=>{
    let n=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.filter(u=>not en or units.any(r=>r.name==u.name and r.at("name_en",default:"") not in ("",none)))
      .map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
    [#n#if indexed and ix.len()>0{super(ix.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let unit-line(en:false)=keys.enumerate().map(((i,k))=>{
    let r=units.find(u=>u.name==k and u.at("name_en",default:"") not in ("",none))
    let n=if en{if r==none{""}else{r.name_en}}else{k}
    if n!=""{if indexed{[#(i+1). #n]}else{n}}
  }).filter(x=>x!=none).join(if en{[; ]}else{[；]})
  let size=9.7pt
  let pitch=15.72pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:83.8pt,bottom:60pt,x:57.2pt),binding:left,
    columns:2,numbering:"1",footer:context{
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},[· #n ·])
    })
  set columns(gutter:21.7pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[（#numbering("一",x)）]}
    else if p.len()==3{[#x. ]}
    else{[（#x）]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if h.level==1{
        align(center,text(font:zh-fangsong,size:13.1pt,[#n#h.body]))
      }else{
        pad(left:2em,text(font:zh-sans,size:size,weight:"bold",[#n#h.body]))
      }
    })
  }
  let centered(c,font:zh-serif,size:12pt,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,sticky:true,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,c)=if c not in (none,"",[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
      [#strong(label)#c]
    })
  }
  let head={
    centered(meta.title,font:zh-sans,size:22.5pt,gap:27pt)
    if authors.len()>0{
      centered(names(),font:zh-kai,size:13.1pt,gap:18pt)
      if unit-line() not in ("",none,[]){
        centered([（#unit-line()）],font:zh-kai,size:10pt)
      }
    }
    if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!="" or g("article_number")!=""{
      pad(left:32pt,right:32pt,{
        set text(font:zh-kai,size:size)
        if has("abstract"){field(text(font:zh-sans)[摘　要：],s("abstract"))}
        field(text(font:zh-sans)[关键词：],meta.keywords_list.join("；"))
        if g("classification")!="" or g("document_code")!="" or g("article_number")!=""{
          set text(font:zh-serif)
          block(width:100%,above:lead,below:lead,{
            set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
            if g("classification")!=""{[#text(font:zh-sans)[中图分类号：]#g("classification")#h(1em)]}
            if g("document_code")!=""{[#text(font:zh-sans)[文献标志码：]#g("document_code")#h(1em)]}
            if g("article_number")!=""{[#text(font:zh-sans)[文章编号：]#g("article_number")]}
          })
        }
      })
    }
    if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
      {
        set text(font:latin-serif,size:size)
        if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:13.1pt,weight:"bold",gap:15pt)}
        if names(en:true) not in ("",none,[]){centered(names(en:true),font:latin-serif,size:10pt)}
        if unit-line(en:true) not in ("",none,[]){
          centered(emph([(#unit-line(en:true))]),font:latin-serif,size:9pt)
        }
        pad(left:32pt,right:32pt,{
          if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
          field([Key words: ],meta.keywords_en_list.join("; "))
        })
      }
    }
  }
  let fund-number=n=>[]
  let notes=(
    if g("received")!=""{[#text(font:zh-sans)[收稿日期：]#g("received")]},
    if not meta.is_blind and g("funding")!=""{[#text(font:zh-sans)[基金项目：]#g("funding")]},
    if not meta.is_blind and g("author_bio")!=""{[#text(font:zh-sans)[作者简介：]#g("author_bio")]},
    if not meta.is_blind and g("contact")!=""{[#text(font:zh-sans)[联系方式：]#g("contact")]},
  ).filter(x=>x!=none)
  let mail=authors.filter(a=>a.at("email",default:"") not in ("",none)).map(a=>[#a.name：#a.email])
  if mail.len()>0{notes.push([#text(font:zh-sans)[电子邮箱：]#mail.join("；")])}
  let foot=counter(footnote)
  set footnote.entry(separator:line(length:25%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:8.25pt,top-edge:8.25pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  let full-front=has("abstract") or has("abstract-en") or g("title_en")!=""
  if full-front{
    {
      set page(columns:1)
      head
      if notes.len()>0{footnote(numbering:fund-number,notes.join(linebreak()))}
    }
  }else{
    place(top,scope:"parent",float:true,clearance:pitch,head)
    if notes.len()>0{footnote(numbering:fund-number,notes.join(linebreak()))}
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:8.25pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:.35pt,align:(x,y)=>if y==0{center}else{left+top})
  show table.cell:set text(size:8.25pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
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
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:8.25pt)[参考文献：])
    render-bib(s("bibliography"),size:8.25pt,leading:4pt,hanging-indent:2em)
  }
}
