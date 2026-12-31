#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let short=g("article_type",d:"regular")=="short"
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let nums(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}
      else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(x:39pt,y:.7in),columns:2,numbering:"1",number-align:bottom+right)
  set columns(gutter:.2in)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>align(left,text(font:latin-sans,fill:rgb("#17638a"),weight:"bold",smallcaps(h)))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):it=>context [#h(4.2mm)#emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:]#h(.35em)]
  show heading.where(level:4):it=>context [#h(4.2mm)#emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:]#h(.35em)]
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else if e!=none and e.func()==heading and e.supplement==[Appendix] and e.numbering==none and r.supplement==auto{
      link(r.target,[Appendix])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  let contains-note(c)={
    if c.func()==footnote{true}
    else if c.has("children"){c.children.any(contains-note)}
    else if c.has("body"){contains-note(c.body)}
    else{false}
  }
  show table: it=>if contains-note(it){
    context{
      let prior=counter(footnote).get().first()
      counter(footnote).update(0)
      {set footnote(numbering:"a");it}
      counter(footnote).update(prior)
    }
  }else{it}
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="graphical-abstract"{
    set page(width:158.4pt,height:70.8pt,margin:0pt,columns:1,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){
      context{
        let art=block(width:158.4pt,{
          show figure:f=>f.body
          s("graphical-abstract")
        })
        let ratio=calc.min(100%,70.8pt/measure(art,width:158.4pt).height*100%)
        align(center+horizon,scale(x:ratio,y:ratio,reflow:true,art))
      }
    }
    return
  }
  if mode in ("extensions","cover-letter"){
    set page(columns:1,numbering:none)
    let k=if mode=="extensions"{"list-of-extensions"}else{"cover-letter"}
    if has(s(k)){
      heading(numbering:none,if mode=="extensions"{[List of Technical Extensions]}else{[Cover Letter]})
      if has(meta.title){align(center,text(size:14pt,meta.title))}
      if authors.len()>0{align(center,authors.map(a=>a.name).join(", "))}
      s(k)
      if mode=="extensions"{refs()}
    }
    return
  }
  if mode=="supplement"{
    set page(columns:1)
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      if has(meta.title){align(center,text(size:14pt,meta.title))}
      if authors.len()>0{align(center,authors.map(a=>a.name).join(", "))}
      s("supplementary")
      refs()
    }
    return
  }
  if has(meta.title) or authors.len()>0 or has(s("abstract")){
    let orgs=authors.map(units).flatten().dedup()
    let front=block(width:100%,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      if has(g("doi")){align(center,text(size:8pt,style:"italic",[Digital Object Identifier #g("doi")]));parbreak()}
      if has(meta.title){block(width:100%,below:10pt,align(center,text(font:latin-sans,size:24pt,fill:rgb("#17638a"),weight:"bold",meta.title)))}
      if authors.len()>0{
        block(width:100%,below:5pt,align(center,text(font:latin-sans,size:11pt,weight:"bold",[
          #authors.map(a=>[#upper(a.name)#super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))]).join(", ",last:" AND ")
          #if has(g("member_grade")){[, #upper(g("member_grade"))]}
        ])))
        for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,text(font:latin-sans,size:8pt,[#super(str(i+1))#u])))}
        for a in authors.filter(a=>a.at("corresponding",default:false)){
          if has(a.at("email",default:"")){block(width:100%,below:4pt,align(center,text(font:latin-sans,size:8pt,[*CORRESPONDING AUTHOR:* #a.name (e-mail: #a.email).])))}
        }
      }
      if named{
        show footnote:f=>[ (#f.body)]
        for v in (g("paper_note"),s("funding"),s("author-note"),s("contact-details")){
          if has(v){block(width:100%,below:3pt,align(center,text(font:latin-sans,size:8pt,v)))}
        }
      }
      if has(s("abstract")) or meta.keywords_list.len()>0{
        block(width:100%,above:14pt,below:10pt,pad(x:38pt,{
          line(length:100%,stroke:.6pt)
          set par(leading:3.5pt,spacing:6pt,justify:true,first-line-indent:0pt)
          if has(s("abstract")){
            block(width:100%,above:8pt,below:8pt,{
              show footnote:f=>[ (Footnote content — integrate into abstract before submission: #f.body)]
              text(size:10.5pt,[#text(font:latin-sans,fill:rgb("#17638a"),weight:"bold")[ABSTRACT] #h(5pt)#s("abstract")])
            })
          }
          if meta.keywords_list.len()>0{
            block(width:100%,above:5pt,below:8pt,text(size:10.5pt,[#text(font:latin-sans,fill:rgb("#17638a"),weight:"bold")[INDEX TERMS] #h(5pt)#meta.keywords_list.sorted(key: lower).join(", ")]))
          }
          line(length:100%,stroke:.6pt)
        }))
      }
    })
    context{
      if measure(front,width:534pt).height < 8in{place(top,scope:"parent",float:true,clearance:12pt,front)}
      else{set page(columns:1);front;set page(columns:2)}
    }
  }
  section("nomenclature",[Nomenclature])
  oni-run-in-headings(slots.at("body",default:[]),levels:(3,4))
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.depth==1)
    let multiple=majors.len()>1
    counter(heading).update(0)
    {
      set heading(numbering:if multiple{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:8pt,below:3pt,sticky:true,align(center,smallcaps([
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){linebreak();h.body}
        ])))
      }
      if majors.len()==0{heading(level:1,[Appendix])}
      a
    }
  }
  if (named and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgment]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("ai-declaration")){parbreak();s("ai-declaration")}
  }
  if named{
    section("author-contributions",[Author Contributions])
    section("competing-interests",[Competing Interests])
  }
  section("data-availability",[Data Availability])
  refs()
  if named and (not short or mode=="preview"){
    if has(s("biography")) or has(s("author-biographies")){
      {
        set text(size:8pt)
        set par(leading:2pt,spacing:3pt)
        show image:set image(width:1in,height:1.25in,fit:"contain")
        show figure.where(kind:image):f=>align(left,f.body)
        s("biography")
        s("author-biographies")
      }
    }
  }
  if mode=="main"{
    if short and named and (has(s("biography")) or has(s("author-biographies"))){notice([Author biographies: Not accepted in Short Papers — remove these before submission.])}
    if has(s("list-of-extensions")){notice([List of technical extensions: Supplied separately.])}
    if named and has(s("cover-letter")){notice([Cover letter: Supplied separately.])}
    if has(s("graphical-abstract")){
      notice([The graphical abstract image is supplied separately. Its accompanying caption and notes are below.])
      show figure.where(kind:image):f=>context {
        let p=oni-parts(f)
        if p==none {return f}
        if p.title!=none {block(width:100%)[Graphical abstract caption: #p.title]}
        if p.translated!=none {p.translated}
        if p.note!=none {p.note}
        p.footnotes
      }
      s("graphical-abstract")
    }
    if has(s("supplementary")){notice([Supplementary material: Not included in this submission.])}
  }else{
    if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical Abstract])}
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if has(s("list-of-extensions")){pagebreak(weak:true);section("list-of-extensions",[List of Technical Extensions])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
  }
}
