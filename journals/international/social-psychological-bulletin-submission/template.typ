#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"initial")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,hyphenate:false,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()={
    block(width:100%,sticky:true,below:15.6pt,align(center,{set par(first-line-indent:0pt);text(size:12pt,weight:"regular",meta.title)}))
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in authors{
        if has(a.at("email",default:"")){pair(if a in ca{[Corresponding author]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}
        if has(a.at("phone",default:"")){pair([Telephone],[#a.name — #a.phone])}
        if has(a.at("fax",default:"")){pair([Fax],[#a.name — #a.fax])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{numbering("A",n.pos().first())}else{[]},supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first())#linebreak()#h.body])))
    }
    let app-number(n)=numbering("A",counter(heading).get().first())+str(n)
    set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let capture(content,source-only:false,images-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if images-only and f.kind==table{f;return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<spb-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[#item.supplement #item.n is supplied separately.])}
    }
    show table:t=>{
      if images-only{t;return}
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<spb-art>])
      if not source-only{block[Uncaptioned table is supplied separately.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<spb-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<spb-note>).any(m=>m.value.loc==e.note.location()) and not query(<spb-inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<spb-source-note>).any(m=>m.value==e.note.location())){e}
  let note-symbol(n)=numbering("a",n)
  let table-body(content)=context{
    let start=here()
    counter("spb-local-note").update(0)
    {
      show footnote:f=>{
        counter("spb-local-note").step()
        context{
          let k=note-symbol(counter("spb-local-note").get().first())
          [#super(k)#metadata((mark:k,loc:f.location(),body:f.body))<spb-note>]
        }
      }
      content
    }
    context{
      let notes=query(selector(<spb-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  let apa-caption(number,title)=if number!=none{block(width:100%,sticky:true,{set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt);[#strong(number)#linebreak()#emph(title)]})}else{title}
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{apa-caption(p.number,p.title);if p.translated!=none{p.translated};v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);apa-caption(p.number,p.title)}
      if p.note!=none{block(width:100%,above:3pt,{show regex("^Note\\."):emph;p.note})}
    }else if p.kind==image{
      p.words;apa-caption(p.number,p.title);if p.translated!=none{p.translated};v(5pt,weak:true);p.body
      if p.note!=none{block(width:100%,above:3pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let inline-notes(content)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<spb-inline-note>]);[ (#f.body)]}
    content
  }
  let export-art(kind:none,legends:false)=context{
    let items=query(<spb-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends and has(p.title){apa-caption([#p.supplement #p.n],p.title)}
      if not legends{if p.kind==table{table-body(p.body)}else{align(center,p.body)}}
      if legends and has(p.title){apa-caption([#p.supplement #p.n],p.title)}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      if not legends and p.kind!=table{p.footnotes}
    }
  }
  let body()={
    oni-run-in-headings(s("body"))
    s("tables");s("figures");if has(s("appendix")){appendix()}
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true)
    export-art(kind:if mode in ("figures","captions"){image}else if mode=="tables"{table}else{none},legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  let cover-data()=if named{
    pair([Article type],g("article_type"))
    pair([Word count],g("word_count"))
    field([Highlights],s("highlights"))
    field([Acknowledgments],s("acknowledgements"))
    field([Preregistration],s("preregistration"))
    field([Funding],s("funding"))
    field([Competing interests],s("competing-interests"))
    field([Data availability],s("data-availability"))
    field([CRediT authorship contribution statement],s("author-contributions"))
    field([Ethics statement],s("ethics"))
    pair([Early-career award eligibility],g("early_career_eligibility"))
    field([Contact details],s("contact-details"))
    field([Suggested reviewers],s("reviewer-suggestions"))
    field([AI use statement],s("ai-declaration"))
    field([Additional author information],s("author-note"))
    field([Cover letter],s("cover-letter"))
  }
  if mode in ("cover","title"){title();cover-data();return}
  if mode=="appendix"{appendix();refs();return}
  let supplement()={
    block(width:100%,sticky:true,below:8pt,text(size:12pt,weight:"regular",meta.title))
    block([Social Psychological Bulletin])
    if named and authors.len()>0{
      block(authors.map(a=>a.name).join(", "))
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{pair([Corresponding author],[#a.name — #units(a).join(", ") #if has(a.at("email",default:"")){a.email}])}
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supporting information],s("supplementary"))
  }
  if mode=="supplement"{supplement();refs();return}
  if mode=="complete" and named{title();cover-data();pagebreak(weak:true)}
  if has(g("running_head")){block(width:100%,{set par(first-line-indent:0pt);g("running_head")})}
  if mode=="complete" and named{block(width:100%,align(center,{set par(first-line-indent:0pt);meta.title}))}else{title()}
  if has(s("abstract")){heading(numbering:none)[Abstract];block({set par(first-line-indent:0pt);s("abstract")})}
  if meta.keywords_list.len()>0{block(width:100%,{set par(first-line-indent:0pt);[#emph[Keywords:] #meta.keywords_list.join(", ")]})}
  pair([Word count],g("word_count"))
  oni-run-in-headings(s("body"))
  s("tables");s("figures")
  refs()
  appendix()
  field([Additional figure legends],s("figure-legends"))
  field([Supplementary captions],s("supplementary-caption"))
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
  }else{
    if has(s("supplementary")){block[Supporting information is supplied separately.]}
    if named and ("cover-letter","highlights","acknowledgements","preregistration","funding","competing-interests","data-availability","author-contributions","ethics","reviewer-suggestions","contact-details","author-note","ai-declaration").any(k=>has(s(k))){block[Submission statements and cover information are supplied in the separate cover letter.]}
  }
}
