#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=if named{k}else{k+"-blind"}
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"applied")
  let applied=kind=="applied" or g("applied_sections",d:false)
  let two=mode in ("main","complete")
  let type-label=if kind in ("applied","mathematical"){"Original Research Paper"}else if kind=="review"{"Review Article"}else if kind=="technical"{"Technical Note"}else{"Short Research Communication"}
  let venue="Image Analysis & Stereology"
  set document(title:meta.title,author:people.map(a=>a.name))
  set columns(gutter:6mm)
  set page(paper:"a4",columns:if two{2}else{1},margin:(x:16mm,top:16mm,bottom:17mm),numbering:"1",number-align:bottom+center,
    header:context if counter(page).get().first()>1 and two{
      set text(font:latin-serif,size:9pt,style:"italic")
      if named and has(g("short_authors")){g("short_authors");h(.5em)}
      if has(g("short_title")){g("short_title")}
    })
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:4pt,first-line-indent:(amount:1.2em,all:false),justify:true)
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:12pt,weight:"regular")
  show heading:set block(width:100%,above:10pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):it=>block(width:100%,sticky:true,upper(it.body))
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show table.cell:set text(size:9pt)
  show table.cell:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  set table(inset:3pt,align:left+top)
  let chosen=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=people.map(unit).flatten().dedup()
  let identity()=if named{
    {
      set par(first-line-indent:0pt,justify:false)
      let names=people.map(a=>{
        let marks=unit(a).map(u=>units.position(x=>x==u)+1).map(str)
        let corr=a in chosen or (chosen.len()==0 and a==fallback)
        [#smallcaps(a.name)#if units.len()>1 and marks.len()>0{super(marks.join(","))}#if corr{super("✉")}]
      })
      if names.len()>0{block(width:100%,text(size:12pt,names.join([, ])))}
      for (i,u) in units.enumerate(){block(width:100%,[#if units.len()>1{super(str(i+1))}#u])}
      for a in people{
        let details=("department","location","address","orcid").map(k=>a.at(k,default:"")).filter(has)
        if details.len()>0{block([#a.name: #details.join("; ")])}
      }
      let mails=people.filter(a=>has(a.at("email",default:"")))
      if mails.len()>0{block([e-mail: #mails.map(a=>a.email).join(", ")])}
    }
  }
  let title()={
    block(width:100%,below:8pt,text(size:10pt,style:"italic",type-label))
    if has(meta.title){block(width:100%,below:10pt,text(font:latin-sans,size:14pt,weight:"bold",upper(meta.title)))}
  }
  let section(label,k,required:false)=if required or present(k){heading(numbering:none,label);if present(k){s(k);parbreak()}}
  let actual-front()={
    set par(first-line-indent:0pt,justify:false)
    title();identity()
    if present(safe("source-note")){section([Title note],safe("source-note"))}
    if named{section([Contact details],"contact-details");section([Author note],"author-note")}
    block(inset:(x:10mm),width:100%,[
      #section([Abstract],"abstract",required:true)
      #if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted(key:k=>lower(k)).join(", ")])}
    ])
    v(10pt)
  }
  let cover()={
    title();identity()
    heading(numbering:none)[Cover letter]
    if named{s("cover-letter")}
    section([Conflict of Interest Declaration],safe("conflicts"),required:true)
    section([Individual Author Contributions],safe("author-contributions"),required:true)
    if g("authors_approved",d:false){block([All listed authors contributed directly to this work and have read and approved the submitted manuscript.])}
    heading(numbering:none)[Language confirmation]
    if g("language_checked",d:false){block([The English language of the manuscript has been checked.])}
    if present(safe("consent")){section([Patient consent],safe("consent"))}
    if named{
      section([Four suggested reviewers],"suggested-reviewers",required:true)
      if has(g("issia_member")){block([ISSIA member author: #g("issia_member")])}
    }
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:2.2pt,entry-spacing:3pt,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let supplementary()={
    title();block(venue);identity()
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement")
    section([Supplementary material captions],"supplementary-caption")
  }
  if mode=="title"{actual-front();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplementary();references();return}
  context if measure(actual-front(),width:178mm).height>200mm{
    {set page(columns:1);actual-front()}
  }else{
    place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,actual-front()))
  }
  let b=s("body")
  let items=if has(b){b.at("children",default:(b,))}else{()}
  let major=("introduction","materials and methods","results","discussion")
  let labels=([Introduction],[Materials and Methods],[Results],[Discussion])
  let canonical(x)=if x.func()==heading and x.at("depth",default:1)==1{
    let name=lower(number-text(x.body))
    if name in ("methods","method","materials & methods","material and methods"){return "materials and methods"}
    if name in major{return name}
    none
  }else{none}
  let known=items.map(canonical)
  let emitted=()
  let ai()=section([AI use declaration],safe("ai-declaration"))
  let mi=known.position(x=>x=="materials and methods")
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  if applied and "introduction" not in known{
    heading(numbering:none)[Introduction]
    emitted.push("introduction")
  }
  for (i,x) in items.enumerate(){
    if stop!=none and i==stop{ai()}
    let c=known.at(i)
    if applied and c!=none{
      let rank=major.position(y=>y==c)
      for j in range(rank){
        let missing=major.at(j)
        if missing not in known and missing not in emitted{heading(numbering:none,labels.at(j));emitted.push(missing)}
      }
      if c=="materials and methods" and lower(number-text(x.body))!="materials and methods"{heading(numbering:none)[Materials and Methods]}else{x}
    }else{x}
  }
  if stop==none{ai()}
  if applied{for (j,k) in major.enumerate(){if k not in known and k not in emitted{heading(numbering:none,labels.at(j))}}}
  s("figures");s("tables")
  if present("appendix"){heading(numbering:none)[Appendix];s("appendix")}
  section([Additional notes],"notes")
  if named{section([Acknowledgements],"acknowledgements")}
  section([Funding],safe("funding"))
  section([Ethics approval],safe("ethics"))
  section([Patient consent],safe("consent"))
  section([Data Availability Statement],safe("data-availability"),required:true)
  section([Conflict of Interest Declaration],safe("conflicts"),required:true)
  section([Materials availability],safe("materials-availability"));section([Code availability],safe("code-availability"))
  references()
  section([Additional figure legends],"figure-legends");section([Table legends],"table-legends")
  if mode!="complete" or not present("supplement"){section([Supplementary material captions],"supplementary-caption")}
  if mode=="complete"{
    if present("supplement"){pagebreak(weak:true);{set page(columns:1);supplementary()}}
    pagebreak(weak:true)
    {set page(columns:1);cover()}
  }
}
