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
  set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:5pt)
  set heading(numbering:none)
  show heading:set text(size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead+6pt,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{let key=lower(h.body.at("text",default:""));strong(upper((introduction:[Introduction],methods:[Materials and Methods]).at(key,default:h.body)))}else if h.level==2{strong(h.body)}else if h.level==3{emph(h.body)}else{underline(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt),stroke:(x,y)=>if y==0{(top:1pt,bottom:1pt)}else{none})
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[No relevant conflicts of interest exist.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let equal=g("co_first_authors").split(regex("\\s*;\\s*")).filter(has)
  let equal-matched=authors.filter(a=>equal.contains(a.name))
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if equal-matched.len()>1 and equal-matched.any(x=>x.name==a.name){super("*")}#if a.at("corresponding",default:false){super("†")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{author-line();if equal-matched.len()>1{pair([Equal contribution],equal-matched.map(a=>a.name).join(", "));[These authors contributed equally to this work.];parbreak()};if equal.len()!=equal-matched.len() or equal-matched.len()==1{pair([Equal contribution],equal.join(", "))}}
    pair([Running title],g("short_title"))
    if named{
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("telephone"))
      pair([Fax],g("fax"))
    }
  }
  let abstract-page()={
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let sections()={
    set par(first-line-indent:0pt)
    let ordered=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]))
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
    let ai=priv("ai-disclosure")
    let filled(k)=has(s(k)) or (k=="methods" and has(ai))
    let print-slot(k,l)={heading(numbering:none,l);if has(s(k)){s(k);parbreak()};if k=="methods"{field([AI disclosure],ai,level:2)}}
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
      if "methods" in matched and "methods" not in emitted{field([AI disclosure],ai,level:2)}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{
      if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}
    }
    if has(s("conclusions")){s("conclusions");parbreak()}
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
  let replay(kind,legends:false,caption-only:false,images-only:false)=context{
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
        if images-only{if p.n!=none{block([#p.supplement #p.n])}}else{cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes}
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){
      heading(numbering:none,[Supplementary appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="graphical"{set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
  else if mode=="supplement"{title();field([Supplementary summary],s("supplementary-summary"));supplement()}
  else if mode=="cover-letter"{title();if named{author-line();s("cover-letter");field([Conflict of Interest],conflict-value);field([Suggested reviewers],s("suggested-reviewers"));field([Excluded reviewers],s("excluded-reviewers"))}}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    abstract-page()
    capture(combined())
    field([Abbreviations],s("abbreviations"))
    field([Ethics approval and consent to participate],priv("ethical-statement"))
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Funding],fund)
    if named{field([Author Contributions],s("author-contributions"))}
    field([Data availability],priv("data-availability"))
    heading(numbering:none,[Conflict of Interest]);conflict-value;parbreak()
    refs()
    if has(s("supplementary")) or has(s("supplementary-caption")) or has(s("appendix")) or has(s("supplementary-summary")){[Supplementary information is available at Cellular & Molecular Immunology’s website.];parbreak()}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends])
      replay(image,legends:true);field([Additional figure captions],s("figure-legends"))
    }
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if mode=="complete" and query(<art-item>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,images-only:true)}
    if has(s("graphical-abstract")){
      if mode=="complete"{heading(numbering:none,[Graphical abstract]);{set figure(numbering:none);s("graphical-abstract")}}
      else{[Graphical abstract is supplied as artwork.];parbreak()}
    }
    if mode=="complete"{field([Supplementary summary],s("supplementary-summary"));supplement();if named{field([Cover letter],s("cover-letter"));field([Suggested reviewers],s("suggested-reviewers"));field([Excluded reviewers],s("excluded-reviewers"))}}else{
      if named and has(s("cover-letter")){[Cover letter supplied separately.];parbreak()}
    }
  }
}
