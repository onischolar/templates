#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let authors=if b{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(n=>n!="").dedup()
  let en-names=p("authors_en").split("\n")
  let en-units=p("affiliations_en").split("\n")
  let cn=latin-serif+zh-serif;let hei=latin-sans+zh-sans
  let t(c,n:10.5pt,f:cn,w:"regular")=text(c,size:n,font:f,weight:w,top-edge:1em,bottom-edge:0pt)
  let row(c,n:10.5pt,f:cn,w:"regular",step:14.7pt,centered:false,just:false)=block(width:100%,{
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - n,spacing:step - n,justify:just)
    if centered{align(center,c)}else{c}
  })
  let people(en:false)=authors.enumerate().map(((i,a))=>{
    let n=if en{if a.at("name_en",default:"")!=""{a.name_en}else{en-names.at(i,default:"")}}else{a.name}
    let ids=a.affiliation_list.map(u=>str(units.position(x=>x==u.name)+1)).dedup().join(",")
    if n==""{[]}else{[#n#if ids!=""{super(ids)}]}
  }).filter(a=>a!=[]).join(h(1.25em))
  let affs(en:false)=units.enumerate().map(((i,u))=>{
    let eu=all-units.find(x=>x.name==u and x.at("name_en",default:"")!="")
    let m=if en{if eu!=none{eu.name_en}else{en-units.at(i,default:"")}}else{u}
    if m==""{[]}else{[#(i + 1). #m]}
  }).filter(x=>x!=[]).join([　])
  let header=context {
    let n=here().page()
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    if n==1{
      row([自 动 化 学 报],n:13pt,f:hei,step:16pt,w:"bold",centered:true)
      row([ACTA AUTOMATICA SINICA],n:9pt,f:latin-serif,step:11pt,centered:true)
    }else{
      let who=if authors.len()>0{authors.first().name}else{""}
      let subject=if g("short_title")!=""{g("short_title")}else{meta.title}
      let c=if calc.even(n){[自 动 化 学 报]}else{[#if who!=""{[#who#if authors.len()>1{[等]}: ]}#subject]}
      grid(columns:(20pt,1fr,20pt),align:center+horizon,
        if calc.even(n){t(str(n),n:9pt)}else{[]},t(c,n:9pt),if calc.odd(n){t(str(n),n:9pt)}else{[]})
    }
    v(3pt);line(length:100%,stroke:.55pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(x:19mm,top:28mm,bottom:31mm),header:header,header-ascent:11mm,footer:none)
  set columns(gutter:6mm)
  set text(font:cn,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4.2pt,spacing:4.2pt,justify:true)
  show regex("[!-~]{48,}"): x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  let front={
    row(meta.title,n:18pt,f:hei,w:"bold",step:23pt,centered:true)
    if authors.len()>0{v(6pt);row(people(),f:zh-fangsong,centered:true)}
    if "abstract" in slots{
      v(8pt);row([#t([摘　要],n:9pt,f:hei,w:"bold")#h(.75em)#slots.abstract],n:9pt,step:11.8pt,just:true)
    }
    if meta.keywords_list.len()>0{
      v(3pt);row([#t([关键词],n:9pt,f:hei,w:"bold")#h(.75em)#meta.keywords_list.join("; ")],n:9pt,step:12pt)
    }
    if g("title_en")!=""{v(11pt);row(g("title_en"),n:12pt,f:latin-sans,step:15pt,w:"bold",centered:true)}
    if people(en:true)!=[]{v(5pt);row(people(en:true),n:9.5pt,f:latin-serif,step:12.8pt,centered:true)}
    if "abstract-en" in slots{
      v(6pt);row([#strong[Abstract]#h(.75em)#slots.at("abstract-en")],n:9.5pt,f:latin-serif,step:12.8pt,just:true)
    }
    if meta.keywords_en_list.len()>0{
      v(3pt);row([#strong[Keywords]#h(.75em)#meta.keywords_en_list.join("; ")],n:9.5pt,f:latin-serif,step:12.8pt)
    }
    v(10pt)
  }
  context {
    if measure(front,width:172mm).height>535pt{set page(columns:1);front}
    else{place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))}
  }
  if not b and (units.len()>0 or p("funding")!="" or p("email")!=""){
    let foot={
      set text(size:8pt);set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
      if p("funding")!=""{block([#p("funding") 资助])}
      if p("funding_en")!=""{block([Supported by #p("funding_en")])}
      if affs()!=[]{block(affs())}
      if affs(en:true)!=[]{block(affs(en:true))}
      if p("email")!=""{block([(E-mail: #p("email"))])}
    }
    context{
      if measure(foot,width:83mm).height>65pt{foot}
      else{place(left+bottom,float:true,clearance:5pt,block(width:100%,{line(length:70%,stroke:.4pt);v(2.5pt);foot}))}
    }
  }
  set heading(numbering:"1.1")
  show heading: hd=>context{
    let d=hd.level
    let n=if d==1{12pt}else{10.5pt}
    let pre=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.8em)]}
    block(sticky:true,width:100%,above:if d==1{10pt}else{7pt},below:5pt,
      row(pre+hd.body,n:n,f:hei,w:"bold",step:14.7pt))
  }
  set figure.caption(separator:h(.45em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  slots.body
  if not b and "acknowledgements" in slots {heading([致谢],numbering:none);slots.acknowledgements}
  let bib=slots.at("bib_entries",default:())
  let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==3)
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    v(7pt);row([References],n:10.5pt,f:latin-serif,w:"bold",centered:true)
    set text(size:8pt)
    {render-bib(slots.at("bib_manual", default: none),leading:3pt,entry-spacing:4pt);if bib.len()>0{oni-bib-default(entries:bib.map(e=>{
      let q=tr.find(x=>x.first()==e.key)
      if e.label!=none{e.insert("label",text(str(e.index),font:latin-serif))}
      if e.lang=="zh" and q!=none{
        let original=q.last()
        e.insert("body",[ #text(q.at(1),font:latin-serif)#linebreak() (#original)])
      }
      e
    }),leading:3pt,entry-spacing:4pt)}}
  }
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
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  if "appendix" in slots {render-appendix(slots.appendix, bare:{heading([附录],numbering:none)})}
  if not b and "biography" in slots {heading([作者简介],numbering:none);slots.biography}
}
