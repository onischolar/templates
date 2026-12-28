#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let cn=zh-serif+latin-serif
  let head=zh-sans+latin-serif
  let a=if meta.is_blind{()}else{meta.authors}
  let au(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v not in ("",none)).dedup()
  let size=10.5pt
  let pitch=12.6pt
  let style(body,size:10.5pt,font:cn,weight:"regular")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    text(font:font,size:size,weight:weight,body)
  }))
  let inline-field(label,body)=block(width:100%,{
    set par(first-line-indent:0pt)
    [#strong(label)#body]
  })
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center,
    footer-descent:3mm,header:counter(footnote).update(0))
  set text(font:cn,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set heading(numbering:(..args)=>{
    let p=args.pos();let n=p.last()
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}
    else if p.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  })
  show heading:set text(font:head,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set text(size:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,inset:(x:3pt,y:4pt),align:center)
  show table:t=>{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt)))
    }else{t}
  }
  style(meta.title,size:15pt,font:head,weight:"bold")
  if get("subtitle")!=""{v(4pt);style([——#get("subtitle")],size:15pt,font:head,weight:"bold")}
  if a.len()>0{
    v(5pt);style(a.map(x=>x.name).join("，"))
    let available=a.map(au).flatten().dedup()
    if available.len()>0{style(available.join("；"))}
  }
  if "abstract" in slots{v(7pt);inline-field([【摘要】],slots.abstract)}
  if meta.keywords_list.len()>0{v(4pt);inline-field([【关键词】],meta.keywords_list.join("；"))}
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  slots.at("body",default:[])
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
  if "appendix" in slots{render-appendix(slots.appendix, bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  let bib=slots.at("bib_entries",default:())
  if slots.bibliography not in (none,[]){
    heading(numbering:none)[参考文献]
    {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)}
    for e in bib{
      block(width:100%,below:2.1pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
  if get("title_en")!="" or "abstract-en" in slots{
    v(11pt)
    if get("title_en")!=""{style(get("title_en"),size:15pt,font:latin-serif,weight:"bold")}
    if get("subtitle_en")!=""{v(4pt);style([——#get("subtitle_en")],size:12pt,font:latin-serif,weight:"bold")}
    if "abstract-en" in slots{v(6pt);inline-field([Abstract: ],slots.at("abstract-en"))}
    if meta.at("keywords_en_list",default:()).len()>0{v(4pt);inline-field([Key Words: ],meta.keywords_en_list.join("; "))}
  }
}
