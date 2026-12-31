#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let mode=m("document_mode",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead+3pt)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("manuscript","complete"){str}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set align(center)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let field(l,v,level:1)=if has(v){heading(numbering:none,outlined:level>1,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{"anonymous-"+k})
  let conflicts()=if has(priv("competing-interests")){priv("competing-interests")}else if m("conflict_status")=="none"{[The authors declare no conflict of interest.]}
  let title-page()={
    if has(meta.title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title))}
    if named{
      let joint=m("joint_authors").split(regex("\\s*;\\s*")).filter(x=>x!="")
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if authors.len()>0{authors.map(a=>[#a.name#if a.name in joint{super("*")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]);parbreak()}
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      if joint.any(n=>authors.any(a=>a.name==n)){[\* These authors contributed equally to this work.];parbreak()}
      for a in contacts{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([ORCID iD],a.at("orcid",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){pair([Present address — #a.name],a.present_address)}}
      pair([Correspondence address],m("correspondence_address"))
      pair([Telephone],m("telephone"))
      s("author-note");parbreak();s("correspondence");parbreak()
    }
    pair([Running title],m("short_title"));pair([Word count],m("word_count"))
  }
  let abstract-rows=(("abstract-background",[Background]),("abstract-objective-rationale",[Objective and rationale]),("abstract-search-methods",[Search methods]),("abstract-outcomes",[Outcomes]),("abstract-wider-implications",[Wider implications]),("abstract-registration-number",[Registration number]))
  let abstract-ready=has(s("abstract")) or abstract-rows.any(x=>has(s(x.first())))
  let abstract-page()={
    heading(numbering:none,outlined:false)[Abstract]
    if has(s("abstract")){s("abstract");parbreak()}
    for (k,label) in abstract-rows{pair(label,s(k))}
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join("; "))}
  }
  let body-content()={
    let ordered=((("introduction"),[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let aliases=(background:"introduction","materials and methods":"methods","patients and methods":"methods","subjects, materials and methods":"methods",conclusion:"discussion")
      let k=aliases.at(label,default:label)
      if k in keys{(k,)}else{()}
    }
    let ppi()={
      field([Ethical approval],priv("ethics"),level:2)
      field([Informed consent],priv("consent"),level:2);field([AI disclosure],s("ai-disclosure"),level:2)
    }
    let filled(k)=has(s(k)) or (k=="methods" and (has(priv("ethics")) or has(priv("consent")) or has(s("ai-disclosure")))) or (k=="discussion" and has(s("limitations")))
    let print-slot(k,l)={heading(l);if has(s(k)){s(k);parbreak()};if k=="methods"{ppi()};if k=="discussion"{field([Study Limitations],s("limitations"),level:2)}}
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
      if "discussion" in matched and "discussion" not in emitted{field([Study Limitations],s("limitations"),level:2)}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l)}}
    if has(s("conclusions")){heading[Conclusions];s("conclusions");parbreak()}
    s("tables");s("figures")
  }
  set footnote.entry(separator:none) if mode in ("figures","tables")
  show footnote.entry:e=>context if not query(<table-note>).any(q=>q.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<source-note>).any(q=>q.value==e.note.location())){e}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{f}else{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jacc-item>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #[is supplied separately.]])}
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<jacc-item>
      #if not source-only{block(width:100%,above:6pt)[[Unnumbered table] is supplied separately.]}
    ])
    show image:it=>pdf.artifact([
      #metadata((kind:image,n:none,supplement:[Figure],body:it,title:none,translated:none,note:none,footnotes:none))<jacc-item>
      #if not source-only{block(width:100%,above:6pt)[Image is supplied separately.]}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-notes(body,i,note:none)={
    counter("table-note-local").update(0)
    context{
      {show footnote:f=>{
        counter("table-note-local").step()
        context{
          let mark=numbering("a",counter("table-note-local").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if has(note){block(note)}
      context for n in query(<table-note>).filter(q=>q.value.table==i){block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])}
    }
  }
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let alt-line(body,title)={
    let values=alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
    block(width:100%,above:4pt,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])
  }
  let replay(kind,legends:false,art-only:false)=context{
    for (i,item) in query(<jacc-item>).map(q=>q.value).filter(v=>v.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if has(item.n) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,if kind==table{align(center,[#if has(item.n){[#item.supplement #item.n. ]}#item.title])}else{[#if has(item.n){[#item.supplement #item.n. ]}#item.title]})}
      if kind==table{cap;table-notes(item.body,i,note:item.note)}
      else{if not legends{align(center,item.body)};if not art-only{cap;alt-line(item.body,item.title);if has(item.note){block(item.note)}}else if has(item.n){block([#item.supplement #item.n])}}
      if not art-only{if has(item.translated){block(item.translated)};item.footnotes}
    }
  }
  let refs()=if has(s("bibliography")){heading(numbering:none,outlined:false)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let supplement-ready=("appendix","supplementary","supporting-information","supplementary-references","supplementary-videos","supplementary-datasets").any(k=>has(s(k)))
  let supplements()={
    set heading(outlined:false)
    title-page()
    heading(numbering:none,outlined:false)[Supplementary data contents]
    context for f in query(selector(figure.where(kind:image).or(figure.where(kind:table))).after(here())){
      let p=oni-parts(f)
      if p!=none and has(p.title){[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). #p.title];parbreak()}
    }
    field([Supplementary video titles],s("supplementary-videos"))
    field([Supplementary dataset titles],s("supplementary-datasets"))
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(heading).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
    set heading(numbering:"A.1",supplement:[Appendix],outlined:false)
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      let p=oni-parts(f)
      if p==none{f}else{
        pagebreak(weak:true)
        let cap=block(width:100%,sticky:f.kind==table,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). #p.title])
        if f.kind==table{cap;table-notes(p.body,"supp-"+str(f.counter.at(f.location()).first()),note:p.note)}
        else{align(center,p.body);cap;alt-line(p.body,p.title);if has(p.note){block(p.note)}}
        if has(p.translated){block(p.translated)};p.footnotes
        pagebreak(weak:true)
      }
    }
    s("appendix");s("supplementary");s("supporting-information");field([Supplementary references],s("supplementary-references"))
  }
  let graphical()={
    set figure(numbering:none)
    heading(numbering:none,outlined:false)[Graphical abstract]
    s("graphical-abstract")
    s("graphical-summary")
  }
  let cover()={
    if named{
      block(text(size:14pt,weight:"bold",meta.title));for a in authors {pair([Author],a.name);for u in units(a){pair([Affiliation],u)};pair([Email],a.at("email",default:""));pair([ORCID iD],a.at("orcid",default:""))};pair([Correspondence address],m("correspondence_address"));pair([Telephone],m("telephone"));field([Cover letter],s("cover-letter"));field([Conflict of interest],conflicts())
    }else{heading(numbering:none)[Cover letter]}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supplements();refs()}
  else if mode=="graphical"{graphical()}
  else if mode in ("figures","tables"){capture(body-content(),source-only:true);replay(if mode=="tables"{table}else{image});if mode=="figures"{s("figure-legends")}}
  else{
    title-page()
    let main-ready=("body","introduction","methods","results","discussion","conclusions").any(k=>has(s(k)))
    if ("introduction","methods","results","discussion","conclusions").any(k=>has(s(k))) or (has(s("body")) and s("body").at("children",default:(s("body"),)).any(n=>n.func()==heading and n.depth<=2)){
      pagebreak(weak:true)
      heading(numbering:none,outlined:false)[Table of contents]
      outline(title:none,depth:2,indent:auto)
    }
    if abstract-ready{pagebreak(weak:true);abstract-page()}
    if main-ready{pagebreak(weak:true)}
    capture(body-content())
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Author contributions],s("author-contributions"));field([CRediT],s("credit"))
    }
    field([Conflict of interest],conflicts())
    field([Data availability],priv("data-availability"))
    if supplement-ready {[Supplementary information is supplied separately.];parbreak()}
    if has(s("bibliography")){pagebreak(weak:true);refs()}
    context if query(<jacc-item>).any(q=>q.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,outlined:false)[Figure legends];replay(image,legends:true);s("figure-legends")
    }
    field([Video legends],s("video-legends"))
    context if mode=="complete" and query(<jacc-item>).any(q=>q.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      context if query(<jacc-item>).any(q=>q.value.kind==image){pagebreak(weak:true);replay(image,art-only:true)}
      if has(s("graphical-abstract")) or has(s("graphical-summary")){pagebreak(weak:true);graphical()}
      if supplement-ready{pagebreak(weak:true);supplements()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else{
      if has(s("graphical-abstract")) or has(s("graphical-summary")){[Graphical abstract is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.]}
    }
  }
}
