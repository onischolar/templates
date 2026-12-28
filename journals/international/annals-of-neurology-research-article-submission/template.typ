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
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}
  ]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig])
  show figure.where(kind:table):set figure(supplement:[Table])
  show ref:r=>context if r.element!=none and r.element.func()==figure and r.element.kind in (image,table){[(#r)]}else{r}
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:7pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict=priv("competing-interests")
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[Nothing to report.]}
  let f=priv("funding")
  let fund=if has(f){f}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    pair([Running head],g("running_head"))
    for (k,l) in (("word_count",[Manuscript words]),("abstract_word_count",[Abstract words]),("figure_count",[Figures]),("table_count",[Tables]),("title_characters",[Title characters]),("running_characters",[Running head characters]),("intro_word_count",[Introduction words]),("discussion_word_count",[Discussion words]),("color_figure_count",[Colour figures])){
      pair(l,g(k))
    }
    if named{
      if authors.len()>0{
        let degrees=g("author_degrees").split(regex(";\s*"))
        authors.enumerate().map(((i,a))=>[#a.name#if degrees.len()==authors.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        if degrees.len()!=authors.len(){pair([Academic degrees],g("author_degrees"))}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
    }
  }
  let abstract-page()={
    let rows=(("abstract-background",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Interpretation]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if (named and has(s("acknowledgements"))) or has(fund){
      heading(numbering:none,[Acknowledgements])
      if named{s("acknowledgements")}
      field([Funding],fund,level:2)
    }
    if named{field([Author Contributions],s("author-contributions"))}
    field([Potential Conflicts of Interest],conflict-value)
    field([Data Availability],priv("data-availability"))
    heading(numbering:none,[Use of Artificial Intelligence])
    let ai=priv("ai-declaration")
    if has(ai){ai}else if g("ai_status")=="none"{[AI was not used in this research, or in the preparation of this manuscript.]}
    parbreak()
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
    field([Trial registration],priv("trial-registration"),level:2)
    field([Reporting guideline],s("reporting-guideline"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Methods],[Results],[Discussion])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and (("ethics","consent","trial-registration").any(k=>has(priv(k))) or has(s("reporting-guideline")))){
      heading(numbering:none,labels.at(i))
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
    s("conclusion")
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[here — see the separate table file.]}else{[here — see the separate figure file.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)#if mode=="main" and f.kind==table{[ #oni-parts(f).title]}])}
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
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not legends{
        counter("local-table-note").update(0)
        context {
          {show footnote:f=>{
            counter("local-table-note").step()
            context {
              let mark=numbering("a",counter("local-table-note").get().first())
              [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
            }
          };p.body}
          if p.note!=none{block(p.note)}
          context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
        }else if p.note!=none{block(p.note)}
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(p.translated)}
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
          for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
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
  let figure-legends()=field([Additional figure legends],s("figure-legends"))
  let graphic()=if has(s("graphical-abstract")){
    set figure(numbering:none)
    show figure:f=>{set image(width:if g("graphical_size")=="wide"{110mm}else{55mm},height:if g("graphical_size")=="wide"{20mm}else{50mm},fit:"contain");f.body}
    align(center,s("graphical-abstract"))
  }
  let social-summary()=if (("social-knowledge","social-question","social-adds","social-impact","social-post").any(k=>has(s(k))) or (named and has(g("correspondence_handle")))){
    heading(numbering:none,[Summary for Social Media If Published])
    if named{pair([X handle],g("correspondence_handle"))}
    for (k,l) in (("social-knowledge",[What is the current knowledge on the topic?]),("social-question",[What question did this study address?]),("social-adds",[What does this study add to our knowledge?]),("social-impact",[How might this potentially impact on the practice of neurology?]),("social-post",[Draft post])){
      field(l,s(k),level:2)
    }
  }
  let supplement()=field([Supplementary material],s("supplementary"))
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{
    title()
    if named{
      pair([Corresponding author],authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.name).join(", "))
      for (k,l) in (("correspondence_email",[Email]),("correspondence_address",[Postal address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){pair(l,g(k))}
      s("cover-letter")
      field([Reviewer suggestions],s("reviewer-suggestions"))
      field([Potential Conflicts of Interest],conflict-value)
    }
  }
  else if mode=="graphical"{graphic();field([Graphical abstract text],s("graphical-abstract-text"))}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");figure-legends()}
  }else{
    title-page()
    if ("body","social-knowledge","social-question","social-adds","social-impact","social-post","abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusion","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))){pagebreak(weak:true)}
    if ("social-knowledge","social-question","social-adds","social-impact","social-post").any(k=>has(s(k))) or (named and has(g("correspondence_handle"))){social-summary();pagebreak(weak:true)}
    abstract-page()
    capture(combined())
    capture(appendices())
    declarations()
    refs()
    context if mode=="complete" and query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures]}else{[Figure Legends]})
      replay(image,legends:mode!="complete")
      figure-legends()
    }
    if mode=="complete"{supplement();if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){heading(numbering:none,[Graphical abstract]);graphic();s("graphical-abstract-text")}}
    if mode!="complete" and (has(s("graphical-abstract")) or has(s("graphical-abstract-text"))){[Graphical abstract is submitted separately. Choose Export file → Graphical abstract preview.];parbreak()}
    if mode!="complete" and has(s("supplementary")){[Supplementary material is submitted separately. Choose Export file → Supplementary material.]}
  }
}
