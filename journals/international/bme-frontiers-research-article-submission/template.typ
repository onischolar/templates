#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let lead=if g("spacing",d:"one_and_half")=="double"{15.6pt}else{8.7pt}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:(amount:15pt,all:true),justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:12pt) if g("line_numbers",d:true) and mode in ("main","main-only","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt)
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set par.line(numbering:none)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt)
  set table(inset:(x:4pt,y:3pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote:f=>context [#pdf.artifact([#metadata(f.location())<bmef-inline-note>]) (#f.body)]
  show footnote.entry:e=>context if not query(<bmef-inline-note>).any(m=>m.value==e.note.location()){e}

  let title()=if has(meta.title){
    block(width:100%,below:14pt,sticky:true,align(center,text(size:17pt,meta.title)))
  }
  let people()=if authors.len()>0{
    block(width:100%,below:6pt,align(center,text(size:12pt,authors.map(a=>[
      #a.name
      #let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if ids.len()>0{super(ids.join(","))}
      #if a in contacts{super("*")}
      #if a in equal{super("†")}
    ]).join(", ",last:", and "))))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u#if not u.ends-with("."){[.]}]))}
    for a in contacts{if has(a.at("email",default:"")){block(width:100%,below:3pt,align(center,[*Address correspondence to:* #a.name; #link("mailto:"+a.email,a.email)]))}}
    if equal.len()>1{block(width:100%,below:4pt,align(center,[†These authors contributed equally to this work.]))}
    if has(s("author-note")){s("author-note")}
  }
  let field(k,label,numbered:false,allow:true)=if allow and has(s(k)){
    if numbered{heading(label)}else{heading(numbering:none,outlined:false,label)}
    s(k)
  }
  let abs()={
    let rows=(("abstract-objective",[Objective]),("abstract-impact",[Impact Statement]),("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{if has(s(k)){[*#l:* #s(k)];parbreak()}}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:5pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let acknowledgements()={
    heading(numbering:none,outlined:false)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("ai-declaration")){[*AI disclosure:* #s("ai-declaration")];parbreak()}
    if named{
      [*Funding:*]
      if has(s("funding")){s("funding")}
      parbreak()
      [*Author contributions:*]
      if has(s("author-contributions")){s("author-contributions")}
      parbreak()
    }
    let dk=if named{"data-availability"}else{"data-availability-blind"}
    [*Data availability:*]
    if has(s(dk)){s(dk)}
    parbreak()
    let ck=if named{"competing-interests"}else{"competing-interests-blind"}
    [*Competing interests:*]
    if has(s(ck)){s(ck)}
    parbreak()
  }
  let appendix()={
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      }
      let tag(n)=[#numbering("A",counter(heading).get().first())#n]
      set figure(numbering:tag)
      set math.equation(numbering:n=>[(#tag(n))])
      s("appendix")
    }
  }
  }
  let supplement()={
    heading(numbering:none,outlined:false)[Supplementary Materials]
    appendix()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if has(s("supplementary-information")){s("supplementary-information")}
    if has(s("supplementary-caption")){s("supplementary-caption")}
  }
  let cover()={
    heading(numbering:none,outlined:false)[Cover letter]
    title()
    if named{
      for a in authors{
        block(width:100%,below:4pt,[#a.name #if a in contacts{text("*")} #units(a).join("; ") #if has(a.at("email",default:"")){a.email} #if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}])
      }
    }
    field("cover-letter",[Summary and significance],allow:named)
    field("cover-confirmation",[Submission and authorship statement],allow:named)
    field("suggested-reviewers",[Suggested reviewers],allow:named)
    field("related-paper",[Related manuscripts],allow:named)
    field("ai-declaration",[AI disclosure])
  }
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{
    show link:it=>if repr(it.dest).starts-with("<oni-ref-"){it.body}else{it}
    title();people();supplement();return
  }
  title();people();abs()
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  let ordered=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("methods",[Materials and Methods]))
  let keys=ordered.map(x=>x.first())
  let heading-text(h)=if h==none{""}else{lower(h.body.at("text",default:""))}
  let match-head(h)={
    let label=heading-text(h)
    if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
    let aliases=(introduction:"introduction",background:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",results:"results",discussion:"discussion")
    let k=aliases.at(label,default:none)
    if k==none{()}else{(k,)}
  }
  let ek=if named{"ethics-approval"}else{"ethics-approval-blind"}
  let ck=if named{"informed-consent"}else{"informed-consent-blind"}
  let method-keys=("methods","experimental-methods","experimental-design","statistical-analysis",ek,ck)
  let filled(k)=if k=="methods"{method-keys.any(x=>has(s(x)))}else{has(s(k))}
  let method-content(items)={
    let des=items.any(n=>n.func()==heading and n.depth==2 and heading-text(n) in ("experimental design","experimental and technical design","study design"))
    let stats=items.any(n=>n.func()==heading and n.depth==2 and heading-text(n)=="statistical analysis")
    let used-design=false
    let used-stats=false
    if not des and has(s("experimental-design")){heading(level:2)[Experimental Design];s("experimental-design");parbreak()}
    for k in ("methods","experimental-methods"){if has(s(k)){s(k);parbreak()}}
    if has(s(ek)){field(ek,[Ethics approval])}
    if has(s(ck)){field(ck,[Informed consent])}
    for n in items{
      n
      if n.func()==heading and n.depth==2{
        if not used-design and heading-text(n) in ("experimental design","experimental and technical design","study design"){
          if has(s("experimental-design")){s("experimental-design");parbreak()}
          used-design=true
        }
        if not used-stats and heading-text(n)=="statistical analysis"{
          if has(s("statistical-analysis")){s("statistical-analysis");parbreak()}
          used-stats=true
        }
      }
    }
    if not stats and has(s("statistical-analysis")){heading(level:2)[Statistical Analysis];s("statistical-analysis");parbreak()}
  }
  let print-slot(k,l)={
    heading(numbering:none,l)
    if k=="methods"{method-content(())}else{s(k)}
    parbreak()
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
  let ranked=()
  let rank=0
  for (i,g) in groups.enumerate(){
    let matched=match-head(g.head)
    if matched.len()>0{rank=calc.min(..matched.map(k=>keys.position(x=>x==k)))+1}
    ranked.push((key:rank*10000+i,group:g))
  }
  groups=ranked.sorted(key:x=>x.key).map(x=>x.group)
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
    if "methods" in matched and "methods" not in emitted{method-content(g.items)}else{
      for k in matched{
        if k not in emitted and has(s(k)){s(k);parbreak()}
      }
      g.items.join()
    }
    emitted+=matched
    parbreak()
  }
  for (k,l) in ordered{
    if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}
  }
  acknowledgements()
  if has(s("supplementary-note")){field("supplementary-note",[Supplementary Materials])}
  refs()
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  field("figure-legends",[Figure legends])
  if has(s("appendix")) or has(s("supplementary-information")) or has(s("supplementary-caption")){
    if mode=="main-only"{block(width:100%,above:8pt,[Supplementary Materials are supplied in a separate file; the references continue from this manuscript.])}
    else{pagebreak(weak:true);supplement()}
  }
  if mode=="complete" and named and ("cover-letter","cover-confirmation","suggested-reviewers","related-paper").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  if mode!="complete" and named and ("cover-letter","cover-confirmation","suggested-reviewers","related-paper").any(k=>has(s(k))){block(width:100%,above:5pt,[The cover letter is supplied separately.])}
}
