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
  let lead=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:12pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if m("line_numbers",default:false) and out!="graphical"
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"bold",size:11.5pt)
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","tables","captions")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let affiliation-mark(n)=str(n)
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:12pt,weight:"bold",hyphenate:false,meta.title))}
    if named{
      block(width:100%,above:8pt,authors.map(a=>{
        let us=units(a).map(u=>affiliation-mark(orgs.position(x=>x==u)+1))
        [#a.name#if us.len()>0{super(us.join(","))}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){[#super(affiliation-mark(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"));pair([Fax],m("correspondence_fax"))
      field([Conflict of interest statement],s("competing-interests"));field([Financial support],s("funding"));field([Authors contributions],s("author-contributions"));field([Data availability],s("data-availability"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
    pair([Short title],m("running_head"));pair([Electronic word count],m("word_count"));pair([Figures],m("figure_count"));pair([Tables],m("table_count"));pair([Clinical trial number],m("trial_registration"));pair([Keywords],meta.keywords_list.join("; "))
  }
  let abstract()={
    let rows=(("abstract-background-aims",[Background & Aims]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){heading(numbering:none)[Abstract];if has(s("abstract")){s("abstract");parbreak()};for (k,l) in rows{pair(l,s(k))}}
    field([Impact and implications],s("impact-and-implications"))
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Materials and methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      if l in ("discussion and conclusions","discussion and conclusion"){return ("discussion","conclusions")}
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
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and has(s(k)){field(l,s(k));emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and has(s(k)){field(l,s(k));emitted.push(k)}}
  }
  let body-content()={sections();s("tables");s("figures")}
  let statements()={
    field([Abbreviations],s("abbreviations"))
    field([Ethics approval],priv("ethics"));field([Informed consent],priv("consent"))
    if not named{field([Conflict of interest statement],priv("competing-interests"));field([Financial support],priv("funding"));field([Data availability],priv("data-availability"))}
    field([Sponsor role],priv("sponsor-role"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],priv("ai-declaration"))
    if named and has(s("acknowledgements")){field([Acknowledgments],s("acknowledgements"))}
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
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[is presented after the reference list.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] is presented after the reference list.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","captions") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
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
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n. #p.title*])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        if legends or complete{
          cap
          if p.translated!=none{block(above:lead,below:lead,sticky:p.note!=none,p.translated)}
          if p.note!=none{block(above:lead,below:lead,p.note)}
          p.footnotes
        }
      }
    }
  }
  let graph()={
    set figure(numbering:none)
    show figure:f=>context{let p=oni-parts(f);if p==none{f.body}else{p.body;p.title;p.note;p.translated;p.footnotes}}
    s("graphical-abstract")
  }
  let references()=if has(s("bibliography")){pagebreak(weak:true);heading(numbering:none)[References];if m("co_first_references",default:false){[Author names in bold designate shared co-first authorship];parbreak()};render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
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
  let supplement()={
    if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")) or has(s("ctat-methods")) or has(s("supplementary-references")){
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      heading(numbering:none)[Supporting Information]
      if has(s("appendix")) or has(s("ctat-methods")) or has(s("supplement")){outline(title:[Table of contents],depth:2);pagebreak(weak:true)}
      if named{field([Investigators],s("supplementary-investigators"))}
      field([CTAT methods],s("ctat-methods"))
      appendix()
      s("supplement")
      field([Supporting Information captions],s("supplementary-caption"));field([Supplementary references],s("supplementary-references"))
    }
  }
  if out=="title"{title()}
  else if out=="graphical"{set page(width:13cm,height:auto,margin:0pt,numbering:none);align(center,graph())}
  else if out=="highlights"{field([Highlights],s("highlights"))}
  else if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter")}}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{title();supplement();references()}
  else{
    title();pagebreak(weak:true)
    abstract()
    if complete and has(s("graphical-abstract")){heading(numbering:none)[Graphical abstract];graph();counter(figure.where(kind:image)).update(0)}
    pagebreak(weak:true)
    if complete{body-content()}else{capture(body-content())}
    statements()
    references()
    if not complete{context if query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}}
    if complete{
      if has(s("figure-legends")){field([Figure legends],s("figure-legends"))}
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")) or has(s("ctat-methods")) or has(s("supplementary-references")){pagebreak(weak:true);supplement()}
      field([Highlights],s("highlights"))
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      context if query(<dii-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none)[Figure captions];replay(image,legends:true)
        if has(s("figure-legends")){s("figure-legends");parbreak()}
      }
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")) or has(s("ctat-methods")) or has(s("supplementary-references")){[Supporting Information is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
    }
  }
}
