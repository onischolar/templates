#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let face=(..latin-serif,..zh-serif)
  let head=zh-strong
  let size=12pt
  let gap=6pt
  let width=450pt
  let side=(210mm-width)/2
  set document(title:meta.title,author:())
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
  if named and meta.authors.len()>0{
    page(paper:"a4",margin:(x:side,y:30mm),header:none,footer:none,numbering:none,{
      title(meta.title,18pt,head)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      let details=g("author_details").split("\n")
      for (i,a) in meta.authors.enumerate(){
        let x=details.at(i,default:"").split("|")
        let f(k,v)=if v!=""{par([#strong(k)#v])}
        block(width:100%,above:14pt,below:8pt,{
          f([姓名：],a.name)
          f([身份证号码：],x.at(0,default:""))
          f([所属机构：],a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup().join("；"))
          f([联系电话：],x.at(1,default:""))
          f([通信地址：],x.at(2,default:""))
          f([E-mail：],a.at("email",default:""))
        })
      }
    })
  }
  title(meta.title,18pt,head)
  front("abstract",[摘要：],meta.keywords_list)
  if "abstract-en" in slots or g("title_en")!=""{
    let names=if named{meta.authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")}else{()}
    if g("title_en")!=""{v(6pt);title(g("title_en"),12pt,latin-serif)}
    if names.len()>0{v(3pt);align(center,text(names.join(", "),font:latin-serif,size:11pt))}
    set text(font:latin-serif,lang:"en",size:10.5pt)
    front("abstract-en",[Abstract: ],meta.keywords_en_list)
  }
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
    align(if heading-item.level==1{center}else{left},text([#if heading-item.level==3{h(2em)}#n#heading-item.body],font:if heading-item.level<=2{head}else{face},size:if heading-item.level==1{size+2pt}else{size},weight:if heading-item.level<=2{"bold"}else{"regular"}))
  })
  set footnote(numbering:"1")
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
  slots.body
  if "appendix" in slots{
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  let refs=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    heading([参考文献],numbering:none)
    render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:5pt,entry-spacing:5pt)
    for e in refs.filter(e=>e.lang=="zh") + refs.filter(e=>e.lang!="zh"){
      block(width:100%,above:2pt,below:2pt,{
        set text(size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
}
