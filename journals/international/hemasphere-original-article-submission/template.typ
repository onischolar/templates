#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"complete")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","tables","captions","manuscript")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let present=m("present_address").split(";").map(str.trim).filter(has).map(x=>x.split("|").map(str.trim))
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:15pt,weight:"bold",hyphenate:false,meta.title))}
    if named{
      block(width:100%,above:8pt,authors.map(a=>{
        let us=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.name#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false){super("*")}#for x in present.filter(x=>x.len()==2 and x.first()==a.name){footnote(numbering:"a",x.at(1))}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}}
      for x in present.filter(x=>x.len()!=2 or not authors.any(a=>a.name==x.first())){pair([Present address],x.join(" | "))}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
    pair([Short title],m("running_head"))
  }
  let abstract()={
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let alias=(background:"introduction",introduction:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",results:"results",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions")
      let k=alias.at(l,default:none)
      if k==none{()}else{(k,)}
    }
    let body=s("body")
    let groups=()
    let group=(head:none,items:())
    for n in if has(body){body.at("children",default:(body,))}else{()}{
      if n.func()==heading and n.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:n,items:())
      }else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    let method-fields()={
      pair([Trial registration],m("trial_registration"))
      field([AI use in methods],priv("ai-methods"),level:2)
      if not named{
        field([Ethics statement],s("ethics-blind"),level:2)
        field([Consent],s("consent-blind"),level:2)
      }
    }
    let filled(k)=has(s(k)) or (k=="methods" and (has(m("trial_registration")) or has(priv("ai-methods")) or (not named and (has(s("ethics-blind")) or has(s("consent-blind"))))))
    let print-slot(k,l)={
      heading(numbering:none,l)
      if k=="methods"{method-fields()}
      if has(s(k)){s(k);parbreak()}
    }
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
      }
      if g.head!=none{g.head}
      if "methods" in matched and "methods" not in emitted{method-fields()}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
  }
  let body-content()={sections();s("tables");s("figures")}
  let title-statements()={
    if named{
      field([Acknowledgments],s("acknowledgements"))
      field([Author contributions (CRediT)],s("author-contributions"))
      field([AI writing assistance],s("ai-writing"))
    }
    let conflict=priv("competing-interests")
    let funding=priv("funding")
    heading(numbering:none)[Conflicts of Interest and Source of Funding]
    if has(conflict){conflict;parbreak()}
    else if m("conflict_status")=="none"{[None declared.];parbreak()}
    if has(funding){funding;parbreak()}
    else if m("funding_status")=="none"{[The authors declare no sources of funding.];parbreak()}
    field([Ethics statement],priv("ethics"))
    field([Consent],priv("consent"))
  }
  let statements()={
    heading(numbering:none)[Data sharing statement]
    if has(priv("data-availability")){priv("data-availability");parbreak()}
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<dii-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n is supplied separately.])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] supplied separately.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<inline-body-note>).any(m=>m.value==e.note.location()) and not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","captions") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("local-table-note").step()
        context{
          let n=counter("local-table-note").get().first()
          [#super(numbering("a",n))#metadata((table:i,mark:numbering("a",n),loc:f.location(),body:f.body))<dii-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for item in query(<dii-table-note>).filter(m=>m.value.table==i){block(width:100%,above:lead,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<dii-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(above:lead,below:lead,sticky:p.note!=none,p.translated)}
        if p.note!=none{block(above:lead,below:lead,p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let supplement()={
    if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      heading(numbering:none)[Supporting Information]
      appendix()
      s("supplement")
      field([Supporting Information captions],s("supplementary-caption"))
    }
  }
  let main-content()={
    show footnote:f=>context [#pdf.artifact([#metadata(f.location())<inline-body-note>]) (#f.body)]
    body-content()
  }
  if out=="title"{title();title-statements()}
  else if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter");field([Previous review comments],s("previous-review-comments"));field([AI disclosure],s("ai-writing"));field([AI use in methods],s("ai-methods"))}}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{title();supplement();references()}
  else{
    if complete{title();title-statements();pagebreak(weak:true)}
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",hyphenate:false,meta.title))}
    if named and not complete and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    abstract()
    main-content()
    statements()
    references()
    if has(s("figure-legends")){field([Additional figure legends],s("figure-legends"))}
    if complete{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
      if named{field([Cover letter],s("cover-letter"));field([Previous review comments],s("previous-review-comments"))}
    }else{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){[Supporting information is supplied separately.];parbreak()}
    }
  }
}
