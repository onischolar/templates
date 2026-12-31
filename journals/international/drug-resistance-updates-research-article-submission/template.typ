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
    pair([Article type],(basic:[Basic Research],clinical:[Clinical Research],epidemiology:[Epidemiology]).at(m("article_type"),default:none))
    pair([Word count],m("word_count"))
  }
  let abs-keys=((("abstract-aims","abstract-objectives"),[Aims]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abstracts()={
    if has(s("abstract")) or abs-keys.any(p=>p.first().any(k=>has(s(k)))){
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-keys{pair(l,keys.map(s).filter(has).join([#parbreak()]))}
      pair([Trial registration],m("trial_registration"))
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let highlights()=field([Highlights],s("highlights"))
  let body-content()={
    set heading(numbering:"1.1")
    let ordered=((("introduction"),[Introduction]),("methods",[Subjects, Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let aliases=(background:"introduction","materials and methods":"methods","patients and methods":"methods","subjects, materials and methods":"methods",conclusion:"conclusions")
      let k=aliases.at(label,default:label)
      if k in keys{(k,)}else{()}
    }
    let ppi()={
      field([Ethics approval],priv("ethics"),level:2)
    }
    let filled(k)=has(s(k)) or (k=="methods" and has(priv("ethics")))
    let print-slot(k,l)={heading(l);if has(s(k)){s(k);parbreak()};if k=="methods"{ppi()}}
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
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<dru-art>])
  }
  let destination(k)=if k==table or out=="complete"{[is presented after the reference list.]}else{[is submitted separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<dru-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dru-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<dru-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","legends") or not query(<dru-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<dru-table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<dru-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    for (i,p) in query(<dru-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table and not caption-only or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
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
  if out=="title"{title()}
  else if out=="cover"{if named{field([Cover letter],s("cover-letter"))}else{heading[Cover letter]}}
  else if out=="highlights"{highlights()}
  else if out in ("figures","tables","legends"){
    capture({body-content();appendix()},source-only:true)
    if out=="tables"{replay(table)}else{replay(image,legends:out=="legends");s("figure-legends")}
  }
  else if out=="supplement"{supplement();references()}
  else{
    title()
    if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
    abstracts()
    capture(body-content())
    statements()
    capture(appendix())
    if named{field([Acknowledgements],s("acknowledgements"))}
    references()
    context if query(<dru-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading[Tables];replay(table)}
    context if query(<dru-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(if complete{[Figures and legends]}else{[Figure legends]})
      replay(image,legends:not complete);s("figure-legends");parbreak()
    }
    if complete{
      if has(s("highlights")){pagebreak(weak:true);highlights()}
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.]}
    }
  }
}
