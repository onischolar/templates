#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10pt
  let pitch=17.5pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:203mm,height:280mm,margin:(top:65pt,bottom:58pt,inside:71pt,outside:55pt),binding:left,columns:2,numbering:"1")
  set columns(gutter:17pt)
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
      text(font:if h.level==1{zh-strong}else{zh-serif},weight:"bold",
        size:size,[#n#h.body])
    })
  }
  let foot=counter(footnote)
  let fund-mark=n=>[]
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
  let centered(c,font:zh-serif,size:12pt,weight:"regular",gap:lead,pos:center)=block(width:100%,sticky:true,above:gap,below:gap,align(pos,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,c,sticky:false)=if c not in ("",none,[]){
    block(width:100%,sticky:sticky,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#c]
    })
  }
  let front={
    centered([#meta.title#if not meta.is_blind and g("funding")!=""{super("*")}],
      font:zh-serif,size:27pt,weight:"bold",gap:pitch,pos:left)
    if authors.len()>0{
      centered(authors.map(a=>a.name).join(h(1.2em)),font:zh-kai,size:10pt,pos:right)
    }
    if has("abstract") or meta.keywords_list.len()>0{
      block(width:100%,above:pitch,below:pitch,{
        set text(font:zh-sans,size:9.5pt)
        set par(leading:8pt,spacing:8pt)
        pad(left:34pt,right:34pt,{
          if has("abstract"){field([内容提要：],s("abstract"))}
          field([关键词：],meta.keywords_list.join(h(1em)))
        })
      })
    }
  }
  let front-note()={
  if not meta.is_blind and g("funding")!=""{
    footnote(numbering:fund-mark,[#super("*") #g("funding")])
  }
  }
  context{
    if query(footnote).len()>(if not meta.is_blind and g("funding")!=""{1}else{0}){
      set page(columns:1)
      front
      front-note()
    }else{
    place(top,scope:"parent",float:true,clearance:pitch,front)
      front-note()
    }
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(size:9pt)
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
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-strong,weight:"bold")[参考文献：])
    render-bib(s("bibliography"),size:8pt,leading:4.5pt,hanging-indent:2em)
  }
  if authors.len()>0{
    let unit=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).dedup()
    if unit.len()>0{align(right,field([作者单位：],unit.join("；")))}
    field([作者简介：],g("author_bio"))
    let emails=authors.filter(a=>a.at("email",default:"") not in ("",none)).map(a=>[#a.name：#a.email])
    field([联系方式：],g("contact"))
    if emails.len()>0{field([电子邮箱：],emails.join("；"))}
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    let tail={
      set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
      if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold")}
      let en=authors.filter(a=>a.at("name_en",default:"") not in ("",none)).map(a=>a.name_en)
      if en.len()>0{centered(en.join(", "),font:latin-serif,size:11pt)}
      if has("abstract-en"){field([Abstract: ],s("abstract-en"),sticky:meta.keywords_en_list.len()>0)}
      field([Keywords: ],meta.keywords_en_list.join("; "))
    }
    tail
  }
}
