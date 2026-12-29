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
  set page(paper:"us-letter",margin:if g("margin_units")=="inch"{(x:0.75in,y:1in)}else{(x:3cm,y:5cm)},numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}
  ]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:7pt)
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
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      let changed=authors.find(a=>a.name==g("present_address_author"))
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      if changed!=none{pair([Present affiliation — #changed.name],g("present_address"))}else{pair([Present affiliation],g("present_address"))}
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      
    }
  }
  let abstract-rows=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
  let abstract-page()={
    if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (k,l) in abstract-rows{pair(l,s(k))}
    }
    pair([Trial registration],priv("trial-registration"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([AI-assisted technology],priv("ai-declaration"))
    field([Data availability statement],priv("data-availability"))
    if has(s("body")) or has(s("introduction")) or has(s("methods")) or has(fund) or has(conflict-value){
      heading(numbering:none,[Disclosures])
      heading(level:2,numbering:none,[Funding])
      if has(fund){fund;parbreak()}
      field([Role of the funder],priv("funding-role"),level:2)
      heading(level:2,numbering:none,[Conflicting Interests])
      if has(conflict-value){conflict-value;parbreak()}
    }
    if named{field([Author contributions],s("author-contributions"))}
    field([Abbreviations],s("abbreviations"))
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
    pair([Trial or review registration],priv("trial-registration"))
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Background],[Methods],[Results],[Discussion],[Conclusion])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods],[Study Design and Methods])) or (l==[Conclusion] and e.body==[Conclusions]) or (l==[Background] and e.body==[Introduction]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","trial-registration").any(k=>has(priv(k)))){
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
  let selected-numbers=g("supplemental_table_numbers").split(regex("[,;\s]+"))
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((loc:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let chosen(p)=p.kind==table and p.n!=none and number-text(p.n) in selected-numbers
  let table-map(p)={
    if p.n==none{return none}
    let xs=query(<art-item>).map(m=>m.value).filter(x=>x.kind==table and x.n!=none)
    let group=xs.filter(x=>chosen(x)==chosen(p))
    let i=group.position(x=>x.loc==p.loc)
    if i==none{p.n}else if chosen(p){[S#(i+1)]}else{str(i+1)}
  }
  show ref:r=>context{
    let loc=if r.element!=none and r.element.func()==figure{r.element.location()}
    let p=if loc!=none{query(<art-item>).map(m=>m.value).find(x=>x.loc==loc and x.kind==table)}
    let extra=if loc!=none{query(<supp-art-item>).map(m=>m.value).find(x=>x.loc==loc)}
    if p!=none and p.n!=none{link(r.target,[Table #table-map(p)])}
    else if extra!=none{
      let group=query(<supp-art-item>).map(m=>m.value).filter(x=>x.kind==extra.kind)
      let offset=if extra.kind==table{query(<art-item>).map(m=>m.value).filter(chosen).len()}else{0}
      [#extra.supplement S#(group.position(x=>x.loc==loc)+offset+1)]
    }
    else{r}
  }
  let destination(k)=if k==table{[here — see Tables after References.]}else{[here — see Figure legends and Figure file.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{
        let p=query(<art-item>).map(m=>m.value).find(x=>x.loc==f.location())
        block(width:100%,above:6pt,below:6pt,[#f.supplement #if f.kind==table and p!=none{table-map(p)}else{n} #if p!=none and chosen(p){[here — see Supplementary material.]}else{destination(f.kind)}])
      }
    }
    show table:t=>pdf.artifact([
      #metadata((loc:none,kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let marks=("a","b","c","d","e","f","g")
          let mark=marks.at(calc.rem(index - 1,marks.len())) * calc.ceil(index/marks.len())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,table-set:"main")=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind and (kind!=table or chosen(x)==(table-set=="supplement"))).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #if kind==table{table-map(p)}else{p.n}.* #p.title])}else{p.title}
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
  let supplementary-body()={
    context counter(figure.where(kind:table)).update(query(<art-item>).map(m=>m.value).filter(chosen).len())
    counter(figure.where(kind:image)).update(0)
    show figure.where(kind:table):set figure(numbering:"S1",supplement:[Table])
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[Figure])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    counter(heading).update(0)
    let appendix=s("appendix")
    if has(appendix){
      let nodes=appendix.at("children",default:(appendix,))
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1)}
      appendix
    }
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  let supplementary()={
    context if query(<art-item>).map(m=>m.value).any(chosen){pagebreak(weak:true);heading(numbering:none,[Supplementary tables]);replay(table,table-set:"supplement")}
    supplementary-body()
  }
  let supplementary-source()={
    show figure:f=>context if f.kind in (image,table){pdf.artifact([#metadata((loc:f.location(),kind:f.kind,supplement:f.supplement))<supp-art-item>])}
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
    show footnote:f=>context pdf.artifact([#metadata(f.location())<source-note>])
    pdf.artifact({s("appendix");s("supplementary")})
  }
  let graphical()={show figure.where(kind:image):set figure(numbering:none);field([Visual abstract],s("graphical-abstract"))}
  if mode=="graphical"{graphical()}
  else if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter");field([Funding],fund);field([Conflicting Interests],conflict-value)}}
  else if mode=="response-letter"{title();if named{s("response-letter")}}
  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();capture(combined(),source-only:true);supplementary();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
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
    context if query(<art-item>).any(x=>x.value.kind==table and not chosen(x.value)){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]})
      replay(image,legends:mode!="complete")
      field([Additional figure captions],s("figure-legends"))
    }
    if mode=="complete"{supplementary();graphical()}
    else{supplementary-source()}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-caption")) or has(s("graphical-abstract"))){
      field([Supplementary captions],s("supplementary-caption"))
      [Supplementary files and appendices are submitted separately. Choose Export file → Supplementary material.]
      if has(s("graphical-abstract")){[Visual abstract: choose Export file → Visual abstract.]}
    }
  }
}
