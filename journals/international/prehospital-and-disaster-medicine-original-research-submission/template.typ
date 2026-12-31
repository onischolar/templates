#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}
  ]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[The authors received no financial support for the research, authorship, and/or publication of this article.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let identity()={
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"));field([Author degrees],s("author-degrees"))
      
    }
    
  }
  let abstract-rows=(("abstract-background",[Introduction]),("abstract-objective",[Study Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
  let abstract-page()={
    if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      parbreak()
      for (k,l) in abstract-rows{pair(l,s(k))}
    }
    pair([Registration],priv("trial-registration"))
    pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))
  }
  let declarations()={
    if named{
      field([Conflict of Interest Statement],conflict-value)
      field([Ethical Approval],priv("ethics"))
      field([Author Contributions],{s("author-contributions");s("credit")})
      field([Use of AI Technology],priv("ai-declaration"))
      if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))}
      field([Abbreviations],s("abbreviations"))
      pair([Abstract word count],g("abstract_word_count"));pair([Manuscript word count],g("main_word_count"))
      field([Funding],fund);field([Consent to participate],priv("consent"));field([Consent for publication],priv("consent-for-publication"));field([Data availability],priv("data-availability"));field([Writing assistance],priv("writing-assistance"))
      for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name: #a.present_address])}}
    }else{field([Ethical Approval],priv("ethics"));field([Use of AI Technology],priv("ai-declaration"))}
  }
  let participants-extra()={
    field([Ethics approval],priv("ethics"),level:3)
    field([Informed consent],priv("consent"),level:3)
  }
  let method-extra(has-participants:false)={
    if not has-participants and (has(priv("ethics")) or has(priv("consent"))){heading(level:2,numbering:none,[Study Participants]);participants-extra()}
    field([Reporting guidelines],s("reporting-note"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","limitations","conclusion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion],[Limitations],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.fields().at("depth",default:0)==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods],[Study Design and Methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let participants=nodes.position(e=>e.func()==heading and lower(number-text(e.body)) in ("study participants","participants"))
    let methods=s("methods")
    let method-nodes=if has(methods){methods.at("children",default:(methods,))}else{()}
    let slot-participants=method-nodes.position(e=>e.func()==heading and lower(number-text(e.body)) in ("study participants","participants"))
    let slot-methods()=for (j,e) in method-nodes.enumerate(){e;if participants==none and j==slot-participants{participants-extra()}}
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and (("ethics","consent","trial-registration").any(k=>has(priv(k))) or has(s("reporting-note")))){
      heading(level:1,numbering:none,labels.at(i))
      if i==1{method-extra(has-participants:participants!=none or slot-participants!=none)}
      if i==1{slot-methods()}else{s(keys.at(i))}
      parbreak()

    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{method-extra(has-participants:participants!=none or slot-participants!=none)}
        if i==1{slot-methods()}else{s(keys.at(i))}
        parbreak()
        done.push(i)
      }else{e;if n==participants{participants-extra()}}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let raw=oni-parts(f)
    let p=if raw==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{raw}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table or mode=="complete"{[is presented after the reference list.]}else{[is supplied separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and f.kind==table{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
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
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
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
    appendices()
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title-page"{identity();if named{declarations()}}

  else if mode=="cover-letter"{identity();if named{s("cover-letter");field([Originality assurances],s("cover-assurances"));field([Prior presentation],s("cover-presentation"));field([Institutions and sponsors],s("cover-sponsors"));field([Writing assistance],priv("writing-assistance"));pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))}}
  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");if mode=="legends"{field([Additional figure captions],s("figure-legends"))}}
  }else{
    if named{identity();if mode=="complete"{declarations()}}
    let main-content=("abbreviations","body","abstract","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))) or abstract-rows.any(x=>has(s(x.first())))
    if named and main-content{pagebreak(weak:true)}
    if not named{title()}
    abstract-page()
    field([Abbreviations],s("abbreviations"))
    capture(combined())
    if named{field([Acknowledgements],s("acknowledgements"))}
    if mode=="complete" and not named{declarations()}
    if mode!="complete" and named{for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name: #a.present_address])}}}
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]});replay(image,legends:mode!="complete");field([Additional figure captions],s("figure-legends"))}
    if mode!="complete" and named and has(s("cover-letter")){parbreak();[Cover letter is supplied separately.];parbreak()}
    if mode=="complete"{supplement();if named{field([Cover letter],s("cover-letter"));field([Originality assurances],s("cover-assurances"));field([Prior presentation],s("cover-presentation"));field([Institutions and sponsors],s("cover-sponsors"))}}else if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-caption")){parbreak();[Supplementary files are submitted separately.];parbreak()}
  }
}
