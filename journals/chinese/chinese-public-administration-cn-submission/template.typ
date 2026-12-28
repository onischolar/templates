#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in ("",none))
    .map(a=>if en{a.name_en}else{a.name}).join("　")
  let biography(en:false)={
    let entries=authors.filter(a=>not en or a.at("name_en",default:"") not in ("",none)).map(a=>{
      let u=a.affiliation_list.map(u=>if en{u.at("name_en",default:"")}else{u.name})
        .filter(x=>x not in (none,""))
      let n=if en{a.name_en}else{a.name}
      if u.len()>0{[#n#if en{[, ]}else{[，]}#u.join(if en{", "}else{"、"})]}
    }).filter(x=>x!=none)
    entries.join(if en{[; ]}else{[；]})
  }
  let size=10.5pt
  let pitch=18.75pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:79pt,bottom:56pt,x:54pt),columns:2,numbering:"1",
    footer:context{
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},[#n])
    })
  set columns(gutter:21pt)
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
    block(width:100%,sticky:true,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      pad(left:2em,text(font:if h.level==1{zh-sans}else if h.level==2{zh-kai}else{zh-serif},
        weight:if h.level==1{"bold"}else{"regular"},[#n#h.body]))
    })
  }
  let centered(c,font:zh-serif,size:10.5pt,weight:"regular",gap:lead)=block(
    width:100%,above:gap,below:gap,sticky:true,align(center,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(6pt,pitch - size),spacing:lead,justify:false)
      c
    }))
  let field(label,c)=if c not in (none,"",[]){
    block(width:100%,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      grid(columns:(auto,1fr),column-gutter:5pt,align:(left+top,left+top),label,c)
    })
  }
  let front={
    if g("doi")!=""{
      block(width:100%,align(left,text(font:zh-serif,size:10.5pt)[DOI：#g("doi")]))
    }
    centered(meta.title,font:zh-serif,size:26pt,weight:"bold",gap:22pt)
    if authors.len()>0{
      centered(names(),font:zh-kai,size:14pt,gap:22pt)
    }
    if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!="" or g("article_number")!=""{
      pad(left:15pt,right:15pt,{
        set text(font:zh-kai,size:size)
        if has("abstract"){field(text(font:zh-sans)[［摘　要］],s("abstract"))}
        field(text(font:zh-sans)[［关键词］],meta.keywords_list.join("；"))
        if g("classification")!="" or g("document_code")!="" or g("article_number")!=""{
          set text(font:zh-serif)
          block(width:100%,{
            set par(first-line-indent:0pt,leading:lead,spacing:lead)
            if g("classification")!=""{[#text(font:zh-sans)[［中图分类号］]#g("classification")#h(1em)]}
            if g("document_code")!=""{[#text(font:zh-sans)[［文献标识码］]#g("document_code")#h(1em)]}
            if g("article_number")!=""{[#text(font:zh-sans)[［文章编号］]#g("article_number")]}
          })
        }
      })
    }
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:25%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  place(top,scope:"parent",float:true,clearance:lead,front)
  if authors.len()>0{
    let notes=(
      if g("funding")!=""{[#text(font:zh-sans)[基金项目：]#g("funding")]},
      if g("author_bio")!=""{[#text(font:zh-sans)[作者：]#g("author_bio")]}
        else if biography() not in (none,"",[]){[#text(font:zh-sans)[作者：]#biography()]},
      if g("contact")!=""{[#text(font:zh-sans)[通信作者：]#g("contact")]},
    ).filter(x=>x!=none)
    let mail=authors.filter(a=>a.at("email",default:"") not in ("",none))
      .map(a=>[#a.name：#a.email])
    if mail.len()>0{notes.push([#text(font:zh-sans)[电子邮箱：]#mail.join("；")])}
    if notes.len()>0{
      footnote(numbering:n=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(font:zh-sans,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:.35pt,align:(x,y)=>if y==0{center}else{left+top})
  show table.cell:set text(font:zh-serif,size:8pt)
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
    block(width:100%,sticky:true,above:lead,below:lead,text(font:zh-sans)[［参考文献］])
    render-bib(s("bibliography"),size:10.5pt,leading:lead,hanging-indent:2.65em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    let tail={
      set text(font:latin-serif,size:size,top-edge:size,bottom-edge:0pt)
      if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:size,weight:"bold",gap:lead)}
      if names(en:true) not in ("",none,[]){centered(names(en:true),font:latin-serif,size:size)}
      let english-field(label,c)=if c not in (none,"",[]){
        block(width:100%,{
          set par(first-line-indent:0pt,hanging-indent:5em,leading:lead,spacing:lead)
          [#strong(label)#h(4pt)#c]
        })
      }
      if has("abstract-en"){english-field([［Abstract］],s("abstract-en"))}
      english-field([［Keywords］],meta.keywords_en_list.join(", "))
      if authors.len()>0{
        if g("author_bio_en")!=""{english-field([［Authors］],g("author_bio_en"))}
        else{english-field([［Authors］],biography(en:true))}
      }
    }
    {
      set page(columns:1)
      tail
    }
  }
}
