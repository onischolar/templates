#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let frame=(paper:"a4",margin:(left:31mm,right:31mm,top:25.4mm,bottom:25.4mm),numbering:none)
  let cen(x,s:14pt,f:zh-serif,w:"bold",a:0pt,b:0pt)=block(width:100%,above:a,below:b,sticky:true,align(center,{
    set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
    text(font:f,size:s,weight:w,x)
  }))
  let n(l)={
    let m=query(<sisu-icle-main>).at(0,default:none)
    let c=counter(page).at(l).first()
    if m!=none and m.location().page()<=l.page(){str(c)}else{numbering("i",c)}
  }
  let f(l)=cen(n(l),s:9pt,f:latin-serif,w:"regular")
  let nums(..a)={
    let d=a.pos()
    if d.len()==1{[第#numbering("一",d.first())章]}else{numbering("1.1",..d)}
  }
  let prefix(hd)=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
  let sec(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set document(title:meta.title,author:authors)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"))}
  page(..frame,header:none,footer:none,{
    v(28mm)
    cen(meta.title,b:6pt)
    if g("subtitle")!="" {cen([——#g("subtitle")],b:6pt)}
    if g("title_en")!="" {v(9mm);cen(g("title_en"),f:latin-serif)}
    if g("subtitle_en")!="" {cen(g("subtitle_en"),f:latin-serif)}
    v(27mm)
    if not blind{
      set text(size:14pt,weight:"bold")
      align(center,grid(columns:(29mm,60mm),align:(right+top,left+top),row-gutter:10pt,
        [专　业：],[汉语国际教育],[届　别：],p("cohort"),[姓　名：],authors.join("、"),[导　师：],p("advisor")))
    }
  })
  set page(..frame,header:none,footer:context f(here()),footer-descent:2mm)
  counter(page).update(1)
  set heading(numbering:nums)
  show heading: h=>context{
    if h.level==1{
      cen([#prefix(h)#h.body],s:18pt,f:zh-sans,a:5pt,b:14pt)
    }else{
      block(width:100%,above:12pt,below:7pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        text(font:zh-sans,size:(15pt,14pt,12pt).at(h.level - 2,default:12pt),weight:"bold")[#prefix(h)#h.body]
      })
    }
  }
  if not blind and "acknowledgements" in slots {
    page(..frame,footer:none,header:none,{sec([鸣谢]);slots.acknowledgements})
  }
  let keylist(xs,l,sep)=if xs.len()>0{
    block(above:12pt,{set par(first-line-indent:2em);[#l#xs.join(sep)]})
  }
  if "abstract" in slots{
    set text(size:10.5pt)
    set par(leading:8pt,spacing:8pt)
    show heading: x=>cen([摘　要],s:14pt,b:14pt)
    sec([摘要]);slots.abstract
    keylist(meta.keywords_list,[关键词：],"；");pagebreak(weak:true)
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en",size:10.5pt)
    set par(first-line-indent:(amount:1.8em,all:true),leading:8pt,spacing:8pt)
    show heading: x=>cen(x.body,s:14pt,f:latin-serif,b:12pt)
    sec([Abstract]);slots.at("abstract-en")
    keylist(meta.keywords_en_list,[Key words: ],"; ");pagebreak(weak:true)
  }
  if "abstract" in slots or "abstract-en" in slots{
    cen([目　录],s:16pt,f:zh-sans,b:14pt)
    context for h in query(heading).filter(x=>x.outlined and x.level<=3){
      block(link(h.location(),pad(left:(h.level - 1)*2em,{
        set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
        [#prefix(h)#h.body#box(width:1fr,repeat[.])#n(h.location())]
      })))
    }
    pagebreak(weak:true)
  }
  counter(page).update(1)
  [#metadata(none)<sisu-icle-main>]
  show quote.where(block:true): q=>block(inset:(x:4em),{
    set text(size:10.5pt)
    set par(justify:true,first-line-indent:0pt,leading:3pt,spacing:3pt)
    q.body
    if q.attribution!=none{align(right,q.attribution)}
  })
  show footnote.entry:set text(size:9pt)
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[绪论]};slots.introduction;pagebreak(weak:true)}
  {
    show heading.where(level:1): q=>{if q.numbering!=none{pagebreak(weak:true)};q}
    slots.body
  }
  if "conclusion" in slots{let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pagebreak(weak:true);
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { pagebreak(weak:true);sec([结论]);slots.conclusion }}
  if slots.bibliography not in (none,[]){
    pagebreak(weak:true)
    show heading: h=>cen(h.body,s:14pt,b:14pt)
    sec([参考文献])
    let e=slots.bib_entries.sorted(key:x=>x.at("order",default:x.index))
    if e.len()==0{render-bib(slots.bibliography,size:12pt,leading:9pt,entry-spacing:9pt,hanging-indent:2em)}
    else{
      {set par(first-line-indent:0pt,hanging-indent:2em,leading:9pt,spacing:9pt); (slots.at("bib_manual", default: none))}
      let es=(e.filter(x=>x.lang!="zh")+e.filter(x=>x.lang=="zh"))
      oni-bib-default(mode:"hanging",entries:if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{es.enumerate().map(((i,x))=>x+(label:[\[#(i+1)\]],))},leading:9pt,entry-spacing:9pt)
    }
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
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix)}
  if not blind and "publications" in slots {pagebreak(weak:true);sec([攻读硕士学位期间科研成果]);slots.publications}
}
