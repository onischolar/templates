#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show:oni-academic-defaults
  let two=meta.at("manuscript_kind",default:"research")=="commentary"
  let face=(..latin-serif,..zh-serif)
  let head=(..latin-serif,..zh-sans)
  let size=if two{10.5pt}else{12pt}
  let gap=if two{6.5pt}else{7pt}
  let gutter=15pt
  let width=if two{38*10.5pt+gutter}else{36*12pt}
  let side=(210mm-width)/2
  set columns(gutter:gutter)
  set document(title:meta.title,author:if meta.is_blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(x:side,y:30mm),header:none,footer:none,numbering:none,columns:if two{2}else{1})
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
    }
    front("abstract",[摘要：],meta.keywords_list)
    if "abstract-en" in slots{
      let e=meta.at("title_en",default:"")
      if e!=""{v(6pt);title(e,12pt,latin-serif)}
      set text(font:latin-serif,lang:"en",size:10.5pt)
      front("abstract-en",[Abstract: ],meta.keywords_en_list)
    }
  }
  if two{place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,frontmatter()))}else{frontmatter()}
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
  let foot=counter(footnote)
  let mark(n,p)=context{
    let start=query(footnote).find(x=>x.location().page()==p)
    let k=if start==none{n}else{calc.max(1,n - foot.at(start.location()).first()+1)}
    if k<=20{str.from-unicode(9311+k)}
    else if k<=35{str.from-unicode(12860 + k)}
    else if k<=50{str.from-unicode(12941 + k)}else{str(k)}
  }
  set footnote(numbering:n=>context mark(n,here().page()))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:(..latin-serif,..zh-fangsong),size:10.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
    block([#link(loc,mark(foot.at(loc).first(),loc.page()))#h(.55em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if not other-style and (b.func()==link and b.dest in native) {flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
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
  let core()={
    show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
    notes(slots.body)
    if "appendix" in slots{heading([附录],numbering:none);notes(slots.appendix)}
  }
  v(7pt)
  core()
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.bibliography
  }
}
