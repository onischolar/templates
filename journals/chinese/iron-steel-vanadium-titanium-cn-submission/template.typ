#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let gap=4.6pt
  let size=10.5pt
  let unit(a)=a.affiliation_list.map(x=>x.name).filter(has)
  let units=authors.map(unit).flatten().dedup()
  let index(a)=unit(a).map(n=>str(units.position(x=>x==n)+1)).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:none)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let front(c,fs:size,face:zh-serif,weight:"regular",where:left)=block(width:100%,above:gap,below:gap,sticky:false,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:gap,spacing:gap)
    align(where,c)
  })
  front(meta.title,fs:22pt,face:zh-strong,weight:"bold",where:center)
  if authors.len()>0{
    front(authors.map(a=>[#a.name#if units.len()>1 and index(a).len()>0{super(index(a).join(","))}]).join([，]),where:center,fs:12pt,face:zh-kai)
    if units.len()>0{
      front([（#units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join([；])）],fs:9pt,where:center)

    }
  }
  if has(slot("abstract")){pad(x:18pt,front([#strong[摘 要：] #slot("abstract")],fs:9pt))}
  if meta.keywords_list.len()>0{pad(x:18pt,front([#strong[关键词：] #meta.keywords_list.join("；")],fs:9pt))}
  if has(get("classification")){pad(x:18pt,front([中图分类号：#get("classification") #if has(get("document_code")){[　文献标识码：#get("document_code")]}],fs:9pt))}
  if has(get("title_en")){front(get("title_en"),fs:12pt,face:latin-serif,weight:"bold",where:center)}
  if authors.len()>0{
    let ea=authors.filter(a=>has(a.at("name_en",default:"")))
    if ea.len()>0{front(ea.map(a=>[#a.name_en#if units.len()>1 and index(a).len()>0{super(index(a).join(","))}]).join([, ]),face:latin-serif,where:center)}
    if units.len()>0{
      let eus=units.enumerate().map(((i,u))=>{
        let a=authors.map(a=>a.affiliation_list).flatten().find(v=>v.name==u and has(v.at("name_en",default:"")))
        if a!=none{if units.len()>1{[#(i+1). #a.name_en]}else{a.name_en}}
      }).filter(has)
      if eus.len()>0{front(eus.join([; ]),fs:9pt,face:latin-serif,where:center)}
    }
  }
  if has(slot("abstract-en")){pad(x:21pt,front([#strong[Abstract:] #slot("abstract-en")],face:latin-serif))}
  if meta.keywords_en_list.len()>0{pad(x:21pt,front([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif))}
  if not meta.is_blind{
    if has(get("funding")){front([基金项目：#get("funding")],fs:9pt)}
    if has(get("author_bio")){front([作者简介：#get("author_bio")],fs:9pt)}
    if has(get("corresponding")){front([通信作者：#get("corresponding")],fs:9pt)}
  }
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-fangsong,size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  show heading.where(level:2):set text(font:zh-serif,size:size,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading:it=>align(left,it)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.65em))
  show figure.caption:set text(size:9pt)
  show figure.caption.where(position:top):set text(font:zh-strong,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:gap,below:gap)
  set table(align:left+top)
  show table.cell:set text(size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(slot("introduction")){let intro-content=slot("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let root=intro-nodes.position(it=>it.func()==heading and it.depth==1)
    if root==none{heading(numbering:none)[0 引言];intro-content}else{
      for it in intro-nodes{
        if it.func()==heading and it.depth==1{{
          set heading(numbering:none)
          show heading:h=>[0 #h.body]
          it
        }}else{it}
      }
    }}
  slot("body")
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(width:100%,above:15pt,below:15pt,sticky:true,text(font:zh-strong,size:size,weight:"bold")[参考文献])
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)}
  }
}
