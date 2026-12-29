#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  let title-page()={
    if g("has_video")=="yes" or has(s("video-legend")){align(right,[Video is part of ms.]);parbreak()}
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Author degrees],g("author_degrees"))
      for a in authors{if has(a.at("email",default:"")){pair(a.name,a.email)}}
      
    }
    pair([Word count],g("word_count"))
    pair([Running title],g("running_head"))
    pair([Funding sources],fund)
  }
  let abstract-rows=(("abstract-background",[Background]),("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
  let abstract-page()={
    if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      parbreak()
      for (k,l) in abstract-rows{pair(l,s(k))}
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if named{field([Acknowledgment],s("acknowledgements"));field([Authors’ Roles],s("author-contributions"))}
    heading(numbering:none,[Financial Disclosures of All Authors])
    field([Financial disclosures for the past 12 months],priv("financial-disclosures"),level:2)
    field([All sources of financial support during the preceding 36 months],priv("financial-support-36-months"),level:2)
    if has(conflict-value){pair([Relevant conflicts of interest],conflict-value)}
    if named{field([Present address],g("present_address"))}
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
    field([Trial registration],priv("trial-registration"),level:2)
    field([Data access and responsibility],priv("data-responsibility"),level:2)
    field([AI use],priv("ai-declaration"),level:2)
  }
  let data-sharing()=field([Data Sharing],priv("data-availability"))
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods],[Study Design and Methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let report()=none
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","trial-registration","data-availability","data-responsibility","ai-declaration").any(k=>has(priv(k)))){
      heading(level:1,numbering:none,labels.at(i))
      if i==1{method-extra()}
      s(keys.at(i))
      parbreak()
      if i==0{report()}
      if i==1{data-sharing()}
    }
    let intro-open=false
    let methods-open=false
    for (n,e) in nodes.enumerate(){
      if e.func()==heading and e.depth==1 and intro-open{report();intro-open=false}
      if e.func()==heading and e.depth==1 and methods-open{data-sharing();methods-open=false}
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{method-extra()}
        s(keys.at(i))
        parbreak()
        done.push(i)
        if i==0{intro-open=true}
        if i==1{methods-open=true}
      }else{e}
    }
    if intro-open{report()}
    if methods-open{data-sharing()}
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[here — see the separate Table file.]}else{[here — see the separate Figure file and Figure legends.]}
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
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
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
  let toc-graphic()={field([Table of Contents summary],s("toc-summary"));{set figure(numbering:none);field([Table of Contents graphic],s("graphical-abstract"))}}
  let supplement()={
    show: oni-figures.with(layout:supplement-layout)
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter")}}
  else if mode=="graphical"{title();toc-graphic()}
  else if mode=="conflict"{title();field([Financial disclosures for the past 12 months],priv("financial-disclosures"));field([All sources of financial support during the preceding 36 months],priv("financial-support-36-months"));field([Relevant conflicts of interest],conflict-value)}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    if named{title-page()}
    let main-content=("abbreviations","body","abstract","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))) or abstract-rows.any(x=>has(s(x.first())))
    if named and main-content{pagebreak(weak:true)}
    if not named{title()}
    abstract-page()
    capture(combined())
    declarations()
    refs()
    field([Video Legend],s("video-legend"))
    capture(appendices())
    if mode=="complete"{context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]});replay(image,legends:mode!="complete");field([Additional figure captions],s("figure-legends"))}
    if mode!="complete" and (has(s("toc-summary")) or has(s("graphical-abstract"))){[The Table of Contents graphic and summary are supplied separately. Choose Export file → Graphical table of contents.];parbreak()}
    if mode!="complete" and named and has(s("cover-letter")){[Cover letter is supplied separately. Choose Export file → Cover letter.];parbreak()}
    if mode=="complete"{supplement();toc-graphic();if named{field([Cover letter],s("cover-letter"))}}else if has(s("supplementary")) or has(s("supplementary-caption")){parbreak();[Supplementary files are submitted separately. Choose Export file → Supplementary material.];parbreak()}
  }
}
