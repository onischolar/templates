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
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+6pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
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
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors have no conflicts of interest to declare]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[No funding was received.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])}}
      for a in authors{if has(a.at("present_address",default:"")){pair([Present address (#a.name)],a.present_address)}}
      pair([Word count],g("word_count"))
      field([Acknowledgements],s("acknowledgements"))
      field([Author contributions (CRediT)],s("author-contributions"))
      field([Funding],fund)
      field([Conflict of interest disclosure],conflict-value)
      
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
  let status(k,flag)=if has(priv(k)){priv(k)}else if g(flag)=="not-applicable"{[Not applicable.]}
  let declarations()={
    field([Clinical perspectives],s("clinical-perspectives"))
    field([Informed consent],status("consent","consent_status"))
    field([Ethics approval],status("ethics","ethics_status"))
    field([Data availability],status("data-availability","data_status"))
    field([AI-assisted technology],priv("ai-declaration"))
    if not named{field([Conflict of interest disclosure],s("competing-interests-blind"));field([Funding],s("funding-blind"))}
  }
  let selected-numbers=g("supplemental_table_numbers").split(regex("[,;\\s]+")).filter(x=>x.match(regex("^[0-9]+$"))!=none).map(int).filter(x=>x > 0).dedup().sorted()
  let combined()={s("body");s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((loc:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let original-index(p)=if p.n!=none and number-text(p.n).match(regex("^[0-9]+$"))!=none{int(number-text(p.n))}
  let chosen(p)=p.kind==table and original-index(p) in selected-numbers
  let table-map(p)={
    let n=original-index(p)
    if n==none{return p.n}
    let earlier=selected-numbers.filter(x=>x < n).len()
    if chosen(p){[S#(earlier+1)]}else{str(n - earlier)}
  }
  show ref:r=>context{
    let el=r.element
    let loc=if el!=none and el.func()==figure{el.location()}
    let extra=if loc!=none{query(<supp-art-item>).map(m=>m.value).find(x=>x.loc==loc)}
    if loc!=none and query(<central-art-item>).any(m=>m.value==loc){
      link(r.target,[Central illustration])
    }else if extra!=none{
      let group=query(<supp-art-item>).map(m=>m.value).filter(x=>x.kind==extra.kind)
      let offset=if extra.kind==table{query(<art-item>).map(m=>m.value).filter(chosen).len()}else{0}
      [#extra.supplement S#(group.position(x=>x.loc==loc)+offset+1)]
    }else if el!=none and el.func()==figure and el.kind==table and el.numbering!=none{
      let n=numbering(el.numbering,..el.counter.at(loc))
      let p=(kind:table,n:n)
      if original-index(p)!=none{link(r.target,[Table #table-map(p)])}else{r}
    }else{r}
  }
  let destination(k)=if k==table{[appears after the references.]}else{[artwork supplied separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{
        let p=(kind:f.kind,n:n)
        block(width:100%,above:6pt,below:6pt,[#f.supplement #if f.kind==table and p!=none{table-map(p)}else{n} #if p!=none and chosen(p){[appears in the supplementary material.]}else{destination(f.kind)}])
      }
    }
    show table:t=>pdf.artifact([
      #metadata((loc:none,kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let table-with-notes(body,note:none)={body;if note!=none{block(note)}}
  let replay(kind,legends:false,table-set:"main")=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind and (kind!=table or chosen(x)==(table-set=="supplement"))).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #if kind==table{table-map(p)}else{p.n}.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let has-central=has(s("central-illustration")) or has(s("central-illustration-caption"))
  let central(art:false)=if has-central{
    heading(numbering:none,[Central illustration])
    {
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
        pdf.artifact([#metadata(f.location())<central-art-item>])
        if art{align(center,v.body)}
        if v.title!=none{block(width:100%,v.title)}else if not art and not has(s("central-illustration-caption")){[Central illustration is supplied separately.];parbreak()}
        if v.translated!=none{block(v.translated)}
        if v.note!=none{block(v.note)}
        v.footnotes
      }
      s("central-illustration")
    }
    if has(s("central-illustration-caption")){s("central-illustration-caption");parbreak()}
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
    set heading(bookmarked:false,outlined:false)
    show figure:f=>context if f.kind in (image,table){pdf.artifact([#metadata((loc:f.location(),kind:f.kind,supplement:f.supplement))<supp-art-item>])}
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
    show footnote:f=>context pdf.artifact([#metadata(f.location())<source-note>])
    pdf.artifact({s("appendix");s("supplementary")})
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter");field([Funding],fund);field([Conflicting Interests],conflict-value)}}
  else if mode=="response-letter"{title();if named{s("response-letter")}}
  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();capture(combined(),source-only:true);supplementary();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"));if has-central{pagebreak(weak:true);central(art:mode=="figures")}}
  }else{
    if named and mode=="complete"{{set page(numbering:none);title-page();pagebreak(weak:true)};counter(page).update(1)}
    title()
    if named and mode!="complete" and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:10pt)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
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
    if has-central{pagebreak(weak:true);central(art:mode=="complete")}
    if mode=="complete"{supplementary()}
    else{supplementary-source()}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-caption"))){
      field([Supplementary captions],s("supplementary-caption"))
      [Supplementary files and appendices are supplied separately.]
    }
  }
}
