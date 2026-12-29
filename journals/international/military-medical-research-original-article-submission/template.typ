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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none and h.body not in ([Acknowledgement],[Acknowledgments],[References],[Acknowledgements]){numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[No relevant conflicts of interest exist.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let address-rows=g("present_address").split(regex("\\s*;\\s*")).filter(has).map(x=>x.split(regex("\\s*\\|\\s*")))
  let address-for(name)=address-rows.enumerate().find(((i,parts))=>parts.len()>=2 and parts.first()==name)
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if address-for(a.name)!=none{super(str(address-for(a.name).first()+1))}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{author-line();for (i,row) in address-rows.enumerate(){if row.len()>=2 and authors.any(a=>a.name==row.first()){[#super(str(i+1)) Present address: #row.slice(1).join("|")];parbreak()}else{pair([Present address],row.join(": "))}}}
    if named{
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
    }
    if named{field([Acknowledgments],s("acknowledgements"));field([Declaration of competing interests],conflict-value)}
  }
  let abstract-page()={
    let keys=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or keys.any(k=>has(s(k.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in keys{pair(label,s(k))}
      pair([Trial registration],g("trial_registration"))
    }
    if meta.at("keywords_list",default:()).len()>0{pair([Keywords],meta.at("keywords_list",default:()).join("; "))}
  }
  let sections()={
    let ordered=(("introduction",[Background]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      let aliases=(introduction:"introduction",background:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",conclusion:"conclusions",conclusions:"conclusions")
      if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion").filter(k=>k in keys)}
      let k=aliases.at(label,default:none)
      if k!=none and k in keys{return (k,)}
      ordered.filter(x=>lower(x.at(1).text)==label).map(x=>x.first())
    }
    let split(nodes,level:1)={
      let groups=()
      let g=(head:none,items:())
      for n in nodes{
        if n.func()==heading and n.depth==level{
          if g.head!=none or g.items.len()>0{groups.push(g)}
          g=(head:n,items:())
        }else{g.items.push(n)}
      }
      if g.head!=none or g.items.len()>0{groups.push(g)}
      groups
    }
    let body=s("body")
    let groups=split(if has(body){body.at("children",default:(body,))}else{()})
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let filled(k)=has(s(k))
    let print-slot(k,l)={heading(numbering:none,l);s(k);parbreak()}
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
      for k in matched{
        if k not in emitted and has(s(k)){s(k);parbreak()}
      }
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{
      if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}
    }
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table or mode=="complete"{[is presented after the reference list.]}else{[is submitted separately.]}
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
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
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
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);part=1}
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
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))

  }
  if mode=="title-page"{title-page()}
  else if mode=="highlights"{field([Highlights],s("highlights"))}
  else if mode=="graphical"{set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    if has(s("abstract")) or has(s("body")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    capture({combined();appendices()})
    field([Abbreviations],s("abbreviations"))
    field([Ethics approval and consent to participate],priv("ethical-statement"))
    field([Funding],fund)
    if named{field([Author contributions],s("author-contributions"))}
    if not named and has(conflict-value){field([Competing interests],conflict-value)}
    heading(numbering:none,[Data availability]);priv("data-availability");parbreak()
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],priv("ai-disclosure"))
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure Legends]})
      replay(image,legends:mode!="complete");field([Additional figure captions],s("figure-legends"))
    }
    if has(s("graphical-abstract")){
      if mode=="complete"{heading(numbering:none,[Graphical abstract]);{set figure(numbering:none);s("graphical-abstract")}}
      else{[Graphical abstract is supplied as artwork.];parbreak()}
    }
    if mode=="complete"{field([Highlights],s("highlights"));supplement()}else{
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("supplementary")) or has(s("supplementary-caption")){[Supplementary information is submitted separately.];parbreak()}
    }
  }
}
