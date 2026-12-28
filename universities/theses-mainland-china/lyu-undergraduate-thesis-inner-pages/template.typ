#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(x=>x!="")}
  let title=g("title")
  set document(title:title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  let center-title(c,face:zh-sans,size:15pt)=block(width:100%,above:10.5pt,below:10.5pt,sticky:true,{
    set text(font:face,size:size,weight:"bold")
    set par(first-line-indent:0pt,leading:21pt-size,spacing:21pt-size,justify:false)
    align(center,c)
  })
  let invisible-heading(c)={
    show heading:_=>[]
    heading(c,numbering:none,level:1,outlined:true,bookmarked:true)
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if has("abstract"){
    center-title([摘　要])
    s("abstract")
    if meta.keywords_list.len()>0{
      v(12pt)
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false)
        text(font:zh-sans,weight:"bold")[关键词：]
        meta.keywords_list.join("；")
      })
    }
    pagebreak(weak:true)
  }
  if has("abstract-en"){
    center-title([ABSTRACT],face:latin-serif)
    {
      set text(font:latin-serif)
      set par(first-line-indent:(amount:2em,all:true))
      s("abstract-en")
      if g("keywords_en")!="" or meta.at("keywords_en_list",default:()).len()>0{
        v(21pt)
        block(width:100%,{
          set par(first-line-indent:0pt,justify:false)
          strong[Key words: ]
          meta.at("keywords_en_list",default:()).join("; ")
        })
      }
    }
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(x=>x.func()==heading) or has("bibliography") or has("appendix") or has("acknowledgements"){
    center-title([目　　录])
    {
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
      show outline.entry: it=>{
        set text(weight:if it.level==1{"bold"}else{"regular"})
        block(width:100%,above:9pt,below:0pt,it)
      }
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }else if not has("abstract") and not has("abstract-en"){
    center-title(title,face:zh-serif)
    if names.len()>0{align(center,names.join("、"))}
  }
  set page(numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  set heading(numbering:"1.1.1")
  let heading-label(..n)={
    let a=n.pos()
    if a.len()<=3{numbering("1.1.1",..a)}
    else if a.len()==4{numbering("（1）",a.last())}
    else if a.len()==5{numbering("①",a.last())}
    else{numbering("1.",a.last())}
  }
  set heading(numbering:heading-label)
  show heading: h=>{
    if h.level==1{pagebreak(weak:true)}
    let fs=if h.level==1{15pt}else if h.level==2{14pt}else{12pt}
    set text(font:if h.level<=2{zh-sans}else{zh-serif},size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:21pt-fs,spacing:21pt-fs)
    block(width:100%,sticky:true,above:if h.level==1{10.5pt}else{9pt},below:if h.level==1{10.5pt}else{21pt-fs},
      if h.level==1{align(center,h)}else{align(left,h)})
  }
  let tag(n)=label("lyu-endnote-"+str(n))
  set footnote(numbering:"①")
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(tag(n),numbering("①",n)))
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
  set table(align:left+top,inset:5pt)
  show table.cell:set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],supplement:[式])
  show math.equation: set block(above:9pt,below:9pt)
  slots.body
  context {
    let notes=query(footnote)
    if notes.len()>0 or has("endnotes"){
      heading([注释],numbering:none)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set par(first-line-indent:0pt,hanging-indent:1.5em)
          [#numbering("①",n)#tag(n) #f.body]
        })
      }
      if has("endnotes"){s("endnotes")}
    }
  }
  if has("bibliography") or has("bib_manual"){
    heading([参考文献],numbering:none)
    {
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
      if slots.bib_entries.len()>0{
        if has("bib_manual"){s("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:9pt,entry-spacing:9pt)
      }else if has("bibliography"){
        render-bib(s("bibliography"),size:12pt,leading:9pt,entry-spacing:9pt)
      }else if has("bib_manual"){s("bib_manual")}
    }
  }
  if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[附录 #numbering("A",a.first()) ]}else{numbering("A.1",..a)}
    })
    set figure(numbering:n=>[#counter(heading).get().first()-#n])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)

    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    render-appendix(s("appendix"))
  }
  if has("acknowledgements") and not meta.is_blind{
    heading([谢辞],numbering:none)
    s("acknowledgements")
  }
}
