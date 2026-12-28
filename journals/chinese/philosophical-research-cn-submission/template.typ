
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let face=(..latin-serif,..zh-serif)
  let head=(..latin-serif,..zh-sans)
  let size=12pt
  let gap=7pt
  let width=36*size
  let side=(210mm-width)/2
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:side,y:30mm),header:none,footer:none,numbering:none)
  set text(font:face,size:size,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:2em,all:true))
  let title(t,s,f)=align(center,block({
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(t,font:f,size:s,weight:"bold")
  }))
  let front(key,name,kw)=if key in slots{
    block(width:100%,above:9pt,below:5pt,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
      par([#strong(name) #slots.at(key)])
      if kw.len()>0{par([#strong(if key=="abstract"{[关键词：]}else{[Keywords: ]})#kw.join(if key=="abstract"{"；"}else{"; "})])}
    })
  }
  let frontmatter()={
    title(meta.title,18pt,head)
    if not meta.is_blind and meta.authors.len()>0{
      v(5pt);align(center,text(meta.authors.map(a=>a.name).join("　"),size:11pt))
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
      let units=meta.authors.map(units-of).flatten().dedup()
      if units.len()>0{align(center,text(units.join("；"),size:10.5pt))}
      let emails=meta.authors.map(a=>a.at("email",default:"")).filter(a=>a!="").dedup()
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      if g("funding")!=""{par(text([基金项目：#g("funding")],size:10.5pt))}
      if g("author_contact")!="" or emails.len()>0{
        par(text([作者信息：#g("author_contact") #emails.join("；")],size:10.5pt))
      }
    }
    front("abstract",[摘要：],meta.keywords_list)
    if g("clc")!=""{block(above:4pt,[中图分类号：#g("clc")])}
  }
  frontmatter()
  let num(..v)={
    let ns=v.pos();let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else{"（"+str(n)+"）"}
  }
  set heading(numbering:num)
  show heading:heading-item=>block(width:100%,above:9pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    let n=if heading-item.numbering==none{[]}else{context [#counter(heading).display(heading-item.numbering)#h(.35em)]}
    align(if heading-item.level==1{center}else{left},text([#n#heading-item.body],font:if heading-item.level<=2{head}else{face},size:if heading-item.level==1{size+2pt}else{size},weight:if heading-item.level<=2{"bold"}else{"regular"}))
  })
  let brief(c)={
    let m=measure(block(width:width,{
      set text(font:face,size:size,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      c
    }))
    m.height<=2*size+gap+.25pt
  }
  let positioned(c)={
    if c.func()==footnote{context if brief(c.body){[（#c.body）]}else{c}}
    else if c.func()==[].func(){c.children.map(positioned).join()}
    else if c.func()==par{par(positioned(c.body))}
    else if c.func()==list.item{list.item(positioned(c.body))}
    else if c.func()==enum.item{enum.item(c.number,positioned(c.body))}
    else{c}
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set figure(gap:5pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  v(7pt)
  positioned(slots.body)
  if "appendix" in slots{
    let appendix-content = slots.appendix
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
        positioned(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  let refs=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual", default: none)
  if refs.len()>0 or manual not in (none,[],[ ]){
    heading([参考文献],numbering:none)
    if manual not in (none,[],[ ]){set text(size:10.5pt);set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false);manual}
    for e in refs.filter(e=>e.lang=="zh") + refs.filter(e=>e.lang!="zh"){
      block(width:100%,above:2pt,below:2pt,{
        set text(size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
  if "abstract-en" in slots or g("title_en")!=""{
    if g("title_en")!=""{v(6pt);title(g("title_en"),12pt,latin-serif)}
    set text(font:latin-serif,lang:"en",size:10.5pt)
    front("abstract-en",[Abstract: ],meta.keywords_en_list)
  }
}
