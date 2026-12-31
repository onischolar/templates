#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let addr=m("present_address").split(regex("\\s*;\\s*")).map(x=>x.split(regex("\\s*\\|\\s*"))).filter(x=>x.len()>1 and x.at(0)!="" and x.at(1)!="")
  let address(a)=addr.filter(x=>x.at(0)==a.name).map(x=>x.slice(1).join("|"))
  let unmatched=addr.filter(x=>not authors.any(a=>a.name==x.at(0)))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()={
    if has(meta.title){block(width:100%,sticky:true,strong(text(size:14pt,meta.title)))}
    if named{
      for (i,a) in authors.enumerate(){
        [#a.name#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#for v in address(a){footnote([Present address: #v])}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for x in unmatched{pair([Present address],x.join(" — "))}
      pair([Collaborating group],m("group_author"))
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
    }
    pair([Word count],m("word_count"))
  }
  let abs-keys=((("abstract-objectives",),[Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abstracts()={
    if has(s("abstract")) or abs-keys.any(p=>p.first().any(k=>has(s(k)))){
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-keys{pair(l,keys.map(s).filter(has).join([#parbreak()]))}
      pair([Trial registration],m("trial_registration"))
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    let keys=(("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-impact",[How this study might affect research, practice or policy]))
    if keys.any(p=>has(s(p.first()))){
      heading[Key messages]
      for (k,l) in keys{
        let v=s(k)
        if has(v){
          heading(level:2,numbering:none,l)
          let nodes=v.at("children",default:(v,))
          if nodes.any(x=>x.func()==list){v}else{list(v)}
          parbreak()
        }
      }
    }
  }
  let body-content()={
    let ordered=((("introduction"),[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let aliases=(background:"introduction","materials and methods":"methods","patients and methods":"methods",conclusion:"conclusions")
      let k=aliases.at(label,default:label)
      if k in keys{(k,)}else{()}
    }
    let ppi()={
      field([Patient and public involvement],s("patient-public-involvement"),level:2)
      field([Ethics approval],priv("ethics"),level:2)
    }
    let filled(k)=has(s(k)) or (k=="methods" and (has(s("patient-public-involvement")) or has(priv("ethics"))))
    let print-slot(k,l)={heading(numbering:none,l);if has(s(k)){s(k);parbreak()};if k=="methods"{ppi()}}
    let doc=s("body")
    let groups=()
    let g=(head:none,items:())
    for n in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if n.func()==heading and n.depth==1{
        if g.head!=none or g.items.len()>0{groups.push(g)}
        g=(head:n,items:())
      }else{g.items.push(n)}
    }
    if g.head!=none or g.items.len()>0{groups.push(g)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){
          if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}
        }
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      if "methods" in matched and "methods" not in emitted{ppi()}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l)}}
    s("tables");s("figures")
  }
  let statements()={
    if named{field([Author contributions],s("author-contributions"));field([CRediT authorship contribution statement],s("credit"))}
    let fund=if has(priv("funding")){priv("funding")}else if m("funding_status")=="none"{[This research received no specific grant from any funding agency.]}
    let conflict=if has(priv("competing-interests")){priv("competing-interests")}else if m("conflict_status")=="none"{[The authors declare no competing interests.]}
    field([Funding],fund)
    field([Declaration of competing interest],conflict)
    field([Patient consent for publication],priv("patient-consent"))
    field([Data availability statement],priv("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the writing process],s("ai-declaration"))
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{f}else{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ard-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if complete{[is presented with the figures.]}else{[is supplied separately.]}])}
      }
    }
    show image:it=>pdf.artifact([
      #metadata((n:none,supplement:[Figure],body:it,title:none,translated:none,note:none,footnotes:none))<ard-art>
      #if not source-only{block(width:100%,above:6pt)[Image is supplied separately.]}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
      show figure.where(kind:table):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<ard-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<ard-table-note>).any(q=>q.value.loc==e.note.location()) and (out!="figures" or not query(<ard-source-note>).any(q=>q.value==e.note.location())){e}
  set footnote.entry(separator:none) if out=="figures"
  let table-notes(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    if p.number!=none or has(p.title){block(width:100%,sticky:true,below:6pt,[#p.number#if p.number!=none and has(p.title){[. ]}#p.title])}
    if has(p.translated){block(sticky:true,p.translated)}
    counter("ard-table-note").update(0)
    let origin=f.location()
    {show footnote:n=>{
      counter("ard-table-note").step()
      context{
        let mark=numbering("a",counter("ard-table-note").get().first())
        [#super(mark)#metadata((table:origin,loc:n.location(),mark:mark,body:n.body))<ard-table-note>]
      }
    };p.body}
    if has(p.note){block(p.note)}
    context for q in query(<ard-table-note>).filter(q=>q.value.table==origin){block(width:100%,above:4pt,[#super(q.value.mark) #q.value.body])}
    p.footnotes
  }
  show figure.where(kind:table):table-notes
  let figures(legends:false)=context for (i,v) in query(<ard-art>).map(x=>x.value).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    if not legends{align(center,v.body)}
    if has(v.n) or has(v.title){block(width:100%,above:6pt,[#if has(v.n){[#v.supplement #v.n. ]}#v.title])}
    if has(v.translated){block(v.translated)}
    if has(v.note){block(v.note)}
    v.footnotes
  }
  let references()=if has(s("bibliography")){heading[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context [Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    let cuts=items.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{items.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:items.len())
      let letter=numbering("A",i+1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>letter+"."+str(n))
      set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
      if items.at(from).func()!=heading or items.at(from).depth!=1{heading[Additional material]}
      items.slice(from,to).join()
    }
  }
  let supplement()=if has(s("supplement")){
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplement"))
  }
  let graphical()={
    set figure(numbering:none)
    field([Graphical abstract],s("graphical-abstract"))
  }
  if out=="title"{title()}
  else if out=="cover"{if named{field([Cover letter],s("cover-letter"))}else{heading[Cover letter]}}
  else if out=="graphical"{graphical()}
  else if out=="figures"{capture({body-content();appendix()},source-only:true);figures();s("figure-legends")}
  else if out=="supplement"{supplement();references()}
  else{
    title()
    abstracts()
    capture(body-content())
    statements()
    capture(appendix())
    if named{field([Acknowledgements],s("acknowledgements"))}
    references()
    context if query(<ard-art>).len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading[Figure legends]
      figures(legends:true);s("figure-legends")
    }
    if complete{
      context if query(<ard-art>).len()>0{pagebreak(weak:true);heading[Figures];figures()}
      if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.]}
    }
  }
}
