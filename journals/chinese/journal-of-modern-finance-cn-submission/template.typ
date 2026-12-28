#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let pitch=16pt
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,pitch - size),spacing:5.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,footer-descent:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let fc=counter(footnote)
  let circ(n)=if n<=50{numbering("①",n)}else{str(n)}
  
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    block(width:100%,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
  }
  set footnote.entry(indent:0pt,clearance:12pt,gap:4pt,separator:line(length:35mm,stroke:.4pt))
  let title()=row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,above:8pt,below:9pt,sticky:true)
  if named and authors.len()>0{
    title()
    row([作者信息],font:zh-strong,size:14pt,weight:"bold",pos:center,below:12pt,sticky:true)
    let details=g("author_bio").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let mails=authors.filter(a=>has(a.at("email",default:"")))
    let corresponding=mails.find(a=>a.at("corresponding",default:false))
    let contact=if corresponding!=none{corresponding}else{mails.first(default:none)}
    for a in authors{
      let u=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let d=details.find(x=>x.first()==a.name)
      let extra=if d!=none{d.last()}else{(
        a.at("position",default:""),a.at("degree",default:"")
      ).filter(has).join("，")}
      row([#a.name#if a.at("corresponding",default:false){[（通讯作者）]}#if u.len()>0{[，#u.join("；")]}#if has(extra){[，#extra]}#if contact!=none and contact.name==a.name{[，E-mail：#contact.email]}],size:10.5pt,below:6pt)
    }
    if has(g("contact_details")){row([通讯信息：#g("contact_details")],below:6pt)}
    if has(g("funding")){row([基金项目：#g("funding")],below:6pt)}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")],below:6pt)}
    pagebreak(weak:true)
  }
  title()
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,below:8pt,sticky:true)}
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],below:4pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],below:4pt)}
  if has(g("jel")){row([#strong[JEL分类号：]#g("jel")],below:5pt)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,below:4pt)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)
  }
  let hn(..xs)={
    let a=xs.pos();let n=a.last()
    if a.len()==1{numbering("一、",n)}else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1.",n)}else if a.len()==4{numbering("(1)",n)}
    else if a.len()==5{numbering("a.",n)}else{numbering("(a)",n)}
  }
  set heading(numbering:hn)
  show heading:set text(font:zh-strong,weight:"regular",size:10.5pt)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(font:zh-serif)
  show heading.where(level:4):set text(font:zh-serif)
  show heading:set block(sticky:true,above:6pt,below:5.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if has(s("body")){s("body")}
  if has(s("appendix")){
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
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual){
    row([参考文献],font:zh-strong,weight:"bold",above:9pt,below:5pt,sticky:true)
    let corrections=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let sorted=entries.sorted(key:e=>(if e.lang=="zh"{0}else{1},e.order))
    let exact=sorted.map(e=>{
      let o=corrections.find(x=>x.first()==e.key)
      if o!=none{e.insert("body",text(o.last()))}
      e
    })
    if has(manual){render-bib(manual,size:9pt,leading:4.5pt,hanging-indent:18pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt)
    }else{
      if exact.len()>0{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        oni-bib-default(mode:"hanging",entries:exact,leading:4.5pt)
      }
    }
  }
}
