#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode",d:"main")
  let lead=8.7pt
  let short=g("running_title")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let names=authors.map(a=>a.name)
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set page(paper:"a4",margin:31.75mm,numbering:"1",number-align:bottom+right,header:context if counter(page).get().first()>1 and has(short){align(center,text(size:10pt,short))})
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","revision","complete"){"1"}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set block(width:100%,above:20pt,below:lead,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set block(inset:(left:12pt))
  set table(align:(x,y)=>if x==0 and y>0{left+top}else{center+top},inset:(x:4pt,y:5pt),stroke:(_,y)=>if y==0{(top:1pt,bottom:1pt)})
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:set par.line(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set text(size:12pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set footnote.entry(separator:if mode in ("tables","figures","legends"){none}else{line(length:30%,stroke:0.5pt)})
  
  let field(label,x)=if has(x){heading(numbering:none,label);x;parbreak()}
  let pair(label,x)=if has(x){[*#label:* #x];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let disclosure=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let has-main=("body","introduction","results","discussion","methods","conclusion").any(k=>has(s(k)))
  let declare=if has-main or has(disclosure){heading(numbering:none,[Conflicts of Interest]);disclosure;parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let title-page()={
    title()
    if has(short){pair([Running title],short)}
    if named{
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if equal.len()>1 and a in equal{super("†")}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      if equal.len()>1 and not has(s("equal-contribution")){[#if equal.len()==2{[These two authors]}else{[These authors]} contributed equally to this work.];parbreak()}
      field([Equal contribution],s("equal-contribution"))
      if contacts.len()>0{pair([Correspondence],contacts.map(a=>a.name).join("; "))}
      for a in authors{if has(a.at("email",default:"")){pair(a.name,a.email)};if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)};if has(a.at("present_address",default:"")){pair([Present address],a.at("present_address"))}}
      pair([Postal address],g("correspondence_address"))
      pair([Correspondence],s("correspondence"))
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("conclusion",[Conclusion]),("methods",[Methods]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      let aliases=(introduction:"introduction",background:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",conclusion:"conclusion",conclusions:"conclusion")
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
  let front-text()={
    let ab=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
    if has(s("abstract")) or ab.any(k=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in ab.zip(([Background],[Methods],[Results],[Conclusions])){if has(s(k)){pair(l,s(k))}}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Highlights],s("highlights"))
    field([Practitioner points],s("practitioner-points"))
  }
  let combined()={sections();field([Ethics statement],priv("ethics"));field([Informed consent],priv("consent"));s("tables");s("figures")}
  let art-data(f,prompt:false)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
    if prompt{block(above:6pt,below:6pt,text(style:"italic",[#f.supplement #n is supplied in the separate #if f.kind==table{[tables]}else{[figures]} file.]))}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>art-data(f,prompt:not source-only)
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>#if not source-only{[Table supplied separately.]}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context pdf.artifact([#metadata(f.location())<source-note>])
      content
    }else{
      
      content
    }
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("table-note-counter").update(0)
    context{
      {show footnote:f=>{
        counter("table-note-counter").step()
        context{
          let mark=numbering("1",counter("table-note-counter").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if has(note){block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,art-only:false)=context{
    set par(first-line-indent:0pt,justify:false)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,sticky:kind==table or p.translated!=none or p.note!=none,above:6pt,below:6pt,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if has(p.translated){block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
      }else{
        if not legends{
          if art-only{if p.n!=none{align(left,strong[#p.supplement #p.n])};align(center,p.body)}
          else{align(center,p.body)}
        }
        if not art-only{
          cap
          if has(p.translated){block(sticky:has(p.note),p.translated)}
          if has(p.note){block(p.note)}
          p.footnotes
        }
      }
    }
  }
  let supplementary()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary information],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){
      set heading(numbering:"A.1",supplement:[Appendix])
      field([Appendices],s("appendix"))
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title();supplementary();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends",art-only:mode=="figures");if mode=="legends"{field([Additional figure legends],s("figure-legends"))}}
  }else{
    title-page()
    front-text()
    if mode=="revision"{capture(combined())}else{combined()}
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none,[Acknowledgments]);s("acknowledgements")
      if has(s("funding")){parbreak();s("funding")};parbreak()
    }
    if named{field([Author contributions],s("author-contributions"))}
    field([Data and Code Availability],priv("data-availability"))
    declare
    refs()
    if mode=="revision"{
      context if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,legends:true);field([Additional figure legends],s("figure-legends"))
      }
      context if query(<art-item>).any(m=>m.value.kind==table){[Tables are supplied in the separate tables file.];parbreak()}
    }else{field([Additional figure legends],s("figure-legends"))}
    if has(s("supplementary")) or has(s("supplementary-caption")) or has(s("appendix")){
      if mode=="complete"{pagebreak(weak:true);supplementary()}
      else{heading(numbering:none,[Supporting Information]);[Supporting information and appendices are supplied as a separate file.]}
    }
  }
}
