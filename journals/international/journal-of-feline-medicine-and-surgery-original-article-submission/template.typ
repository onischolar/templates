#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if meta.at("line_numbers",default:true) and mode=="main"
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if named and g("conflict_status")=="none"{[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
  let fund=if has(priv("funding")){priv("funding")}else if named and g("funding_status")=="none"{[The authors received no financial support for the research, authorship, and/or publication of this article.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "));pair([Post-nominals],g("correspondence_postnominals"))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      for a in authors{if has(a.at("present_address",default:"")){pair([Current affiliation],[#a.name: #a.present_address])}}
      field([Acknowledgements],s("acknowledgements"))
      field([Author note],s("author-note"))
      heading(numbering:none)[Funding];fund;parbreak()
      heading(numbering:none)[Conflict of interest];conflict-value;parbreak()
      field([Data availability],s("data-availability"))
      field([Ethics committee identifying details],s("ethics-details"));field([Consent identifying details],s("consent-details"))
      field([Author contributions],s("author-contributions"));field([CRediT],s("credit"))
      field([Writing assistance],s("writing-assistance"))

      
    }
    
  }
  let abstract-rows=(("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions and relevance]))
  let abstract-page()={
    pair([Keywords],meta.keywords_list.join("; "))
    if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      parbreak()
      for (k,l) in abstract-rows{pair(l,s(k))}
    }

  }
  let plain-language()={field([Plain language summary],s("plain-language-summary"))}
  let declarations()={
    heading(numbering:none)[Ethical approval]
    if has(priv("ethics")){priv("ethics");parbreak()}
    heading(numbering:none)[Informed consent]
    if has(priv("consent")){priv("consent");parbreak()}
    if has(priv("consent-for-publication")){priv("consent-for-publication");parbreak()}
    field([AI-assisted technology],priv("ai-declaration"))
  }
  let method-extra()={
    field([Ethical review details],priv("ethics-details"),level:2)
    field([Consent details],priv("consent-details"),level:2)
    field([Reporting guidelines],s("reporting-note"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.fields().at("depth",default:0)==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods],[Study Design and Methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and (("ethics-details","consent-details").any(k=>has(priv(k))) or has(s("reporting-note")))){
      heading(level:1,numbering:none,labels.at(i))
      if i==1{method-extra()}
      s(keys.at(i))
      parbreak()

    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{method-extra()}
        s(keys.at(i))
        parbreak()
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    let p=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[is presented after the reference list.]}else{[is supplied separately.] }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      content
    }else{show footnote:f=>context{[#metadata(f.location())<jfms-body-note> (#f.body)]};content}
  }
  show footnote.entry:e=>context if not query(<jfms-body-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let supplement-layout(p)=if p.kind==table{oni-figure-layout((..p,body:table-with-notes(p.body,("supplement",p.number),note:p.note),note:none))}else{oni-figure-layout(p)}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alts).flatten()+alts(c.at("body",default:none))}
  let altline(body,title)={let v=alts(body).filter(a=>a not in (none,"") and a!=plain(title)).dedup();block(width:100%,[*Alt text:* #if v.len()>0{v.join("; ")}else{[Not supplied.]}])}
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
      }else{
        if not legends{align(center,p.body)}
        cap
        altline(p.body,p.title)
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){
        heading(numbering:none)[Appendix A]
        counter(heading).update(1)
        part=1
      }
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let supplement()={
    show: oni-figures.with(layout:supplement-layout)
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter");field([Writing assistance],priv("writing-assistance"))}}
  else if mode=="plain-language"{title();plain-language()}

  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    if named{{set par.line(numbering:none);title-page()}}
    let main-content=("body","abstract","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))) or abstract-rows.any(x=>has(s(x.first())))
    if named and main-content{pagebreak(weak:true)}
    if not named{title()}
    abstract-page()
    if mode=="complete"{plain-language()}
    if mode!="complete" and has(s("plain-language-summary")){[Plain language summary is supplied separately.];parbreak()}
    capture(combined())
    declarations()
    refs()
    capture(appendices())
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);set par.line(numbering:none);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]});replay(image,legends:mode!="complete");field([Additional figure captions],s("figure-legends"))}
    if mode!="complete" and named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    if mode=="complete"{supplement();if named{field([Cover letter],s("cover-letter"))}}else if has(s("supplementary")) or has(s("supplementary-caption")){parbreak();[Supplementary files are submitted separately.];parbreak()}
  }
}
