#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let authors=if meta.is_blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,[],[ ],"",())
  let fs=11pt
  let pitch=16pt
  let lead=pitch - fs
  let row(c,font:zh-serif,size:9pt,line-height:14pt,weight:"regular",where:left,above:0pt,below:none,sticky:false)=if ok(c){
    block(width:100%,above:above,below:if below==none{line-height - size}else{below},sticky:sticky,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:line-height - size,spacing:line-height - size,justify:where==left)
      c
    }))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90.7pt,top:79.5pt,bottom:78pt),
    numbering:"1",number-align:center+bottom,header:align(center,{
      set text(font:zh-kai,size:11pt)
      [《图书馆论坛》#if g("publication_year")!=""{[#g("publication_year") 年]}]
      v(3pt)
      line(length:100%,stroke:.5pt)
    }))
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading.where(level:1):h=>context{
    let first=query(heading.where(level:1)).first(default:none)
    if first!=none and first.location()==h.location() and h.body in ([引言],[前言],[Introduction]){
      counter(heading).update(0)
      block(width:100%,sticky:true,above:lead,below:lead,{
        set text(font:zh-strong,size:fs,weight:"bold",top-edge:fs,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        [0 #h.body]
      })
    }else{h}
  }
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading:set text(font:zh-strong,size:fs,weight:"bold",top-edge:fs,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let has-funding=not meta.is_blind and g("funding")!=""
  set footnote(numbering:n=>str(calc.max(1,n - int(has-funding))))
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,font:zh-strong,size:16pt,line-height:22pt,weight:"bold",sticky:true)
  if authors.len()>0{
    row(authors.map(a=>a.name).join("，"),font:zh-kai,sticky:true)
  }
  if has-funding{
    footnote(numbering:_=>[],[#strong[基金项目：]#g("funding")])
  }
  if ok(s("abstract")){row([#strong[摘 要] #s("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0{
    row([#strong[关键词] #meta.keywords_list.join("　")],font:zh-kai)
  }
  if not meta.is_blind and g("citation_info")!=""{
    row([#strong[引用本文格式] #g("citation_info")],font:zh-kai)
  }
  row(g("title_en"),font:latin-serif,size:16pt,line-height:22pt,weight:"bold",above:14pt,sticky:true)
  let en=authors.filter(a=>ok(a.at("name_en",default:none))).map(a=>a.name_en)
  if en.len()>0{row(en.join("　"),font:latin-serif,sticky:true)}
  if ok(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Key Words] #meta.keywords_en_list.join("; ")],font:latin-serif)
  }
  v(10pt)
  set figure(numbering:"1",gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:.4pt,align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if ok(s("appendix")){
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
  if not meta.is_blind and ok(s("acknowledgements")){
    row([#strong[致谢] #s("acknowledgements")],size:9pt,above:6pt)
  }
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    row([参考文献],font:zh-kai,weight:"bold",above:13pt,below:5pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:16pt)
  }
  if authors.len()>0{
    let bios=if g("author_bio")!=""{g("author_bio")}else{authors.map(a=>[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).join("；")]}]).join("；")}
    row([#strong[作者简介] #bios],font:zh-kai,size:8pt,line-height:12pt,above:10pt)
    if g("contact")!=""{row([#strong[联系方式] #g("contact")],font:zh-kai,size:8pt,line-height:12pt)}
  }
  if g("received_date")!=""{row([#strong[收稿日期] #g("received_date")],font:zh-kai,size:8pt,line-height:12pt)}
}
