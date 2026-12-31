#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote:f=>{
    counter("ageing-note").step()
    context{let n=counter("ageing-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ageing-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  let field(label,v)=if has(v){block(width:100%,[#emph(label) #v])}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(left,strong(meta.title)))}
  let article()=block((research:[Research Article],review:[Review Article],forum:[Forum Article],"book-review":[Book Review]).at(m("article_type",default:"research")))
  let signatures()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,strong(a.name))
      for u in units(a){block(u)}
      for (label,k) in (([Email:],"email"),([ORCID:],"orcid"),([Present address:],"present_address"),([Social media:],"social_media"),([Address:],"address")){field(label,a.at(k,default:""))}
    }
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Address:],m("correspondence_address"))
    part("contact-details",[Contact details])
    heading(numbering:none)[Competing interests]
    if has(s("conflicts")){s("conflicts")}else if m("no_conflicts",default:false){[The author(s) declare none.]};parbreak()
  }
  let count()=field([Word count:],m("word_count"))
  let declarations()={
    if named{part("acknowledgements",[Acknowledgements]);part("funding",[Funding]);part("author-contributions",[Author contributions])}
    statement("ai-writing",[AI writing assistance]);statement("data-availability",[Data availability statement])
  }
  let abstract()={
    part("abstract",[Abstract])
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Method],[Methods],[Materials and Methods],[Methodology]))
    let ending=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Findings]))}else{let next=nodes.enumerate().find(x=>x.at(0)>method and x.at(1).func()==heading and x.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("ai-methods")){
      if method==none{heading[Methods]}
      field([Ethical considerations:],safe("ethics"));field([AI-assisted methods:],safe("ai-methods"))
    }
    for (i,e) in nodes.enumerate(){if i==ending{eth()};e};if ending==none{eth()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let capture(doc,only:false,append:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ageing-art>])
      if not only{block(width:100%,[< Insert #f.supplement #if n!=none{n} #[about here] >])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ageing-art> #if not only{[< Insert unnumbered table about here >]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show heading:h=>if append and h.depth==1{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ageing-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context{
    for (i,p) in query(<ageing-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if i>0 and (kind==table or graphics){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      if kind==table and (p.n!=none or p.title!=none){block(width:100%,sticky:true,[#p.supplement #if p.n!=none{p.n}. #p.title])}
      if kind==table{
        counter("ageing-note-table").update(0)
        {
          show footnote:f=>{counter("ageing-note-table").step();context{let n=counter("ageing-note-table").get().first();[#super(str(n))#metadata((table:i,mark:n,body:f.body))<ageing-table-note>]}}
          p.body
        }
        if p.note!=none{block(p.note)}
        context{let ns=query(<ageing-table-note>).filter(m=>m.value.table==i);if ns.len()>0{block(width:100%,[Notes: #ns.map(item=>[#super(str(item.value.mark)) #item.value.body]).join([; ])])}}
      }else if graphics{align(center,p.body);if p.n!=none or p.title!=none{block(width:100%,above:4pt,[#p.supplement #p.n. #p.title])}}
      if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
    }
  }
  let endnotes(after:none,manual:true,new-page:false)=context{
    let scope=selector(<ageing-note>).before(here())
    let boundary=if after!=none{query(<ageing-boundary>).find(m=>m.value==after)}else{none}
    let items=query(if boundary==none{scope}else{scope.after(boundary.location())})
    if items.len()>0 or (manual and has(s("notes"))){
      if new-page{pagebreak(weak:true)}
      heading(numbering:none)[Notes]
      for k in items{block(width:100%,[#k.value.n. #k.value.body])}
      if manual{s("notes")}
    }
  }

  let appendix(only:false)=if has(s("appendix")){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]};a
  }

  let supp()={
    [#metadata("supplement")<ageing-boundary>]
    title();heading(numbering:none,[Supplementary material]);part("supplement-description",[Description])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    appendix();s("supplementary");endnotes(after:"supplement",manual:false)
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{article();title();count();signatures();if named{declarations()};endnotes(manual:false)}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true);endnotes(manual:false)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table);endnotes(manual:false)}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter]);endnotes(manual:false)}}
  else{
    if named{article();title();count();signatures();pagebreak(weak:true)}else{article();count()}
    title();abstract()
    capture(clean-body())
    declarations()
    endnotes()
    refs()
    [#metadata("art")<ageing-boundary>]
    context{if query(<ageing-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}}
    part("table-legends",[Additional table notes])
    context{if query(<ageing-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image,graphics:true)}}
    part("figure-legends",[Additional figure legends])
    endnotes(after:"art",manual:false)
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supplement-description")){pagebreak(weak:true);supp()}
      if named{[#metadata("cover")<ageing-boundary>];part("cover-letter",[Revision letter]);endnotes(after:"cover",manual:false)}
    }else{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supplement-description")){block([Appendices and additional materials are supplied separately as supplementary material.])}
      if named and has(s("cover-letter")){block([Revision letter is supplied separately.])}
    }

  }
}
