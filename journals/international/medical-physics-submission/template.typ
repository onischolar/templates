#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode",d:"main")
  let kind=g("article_type",d:"original")
  let fs=if g("font_size",d:"12")=="11"{11pt}else{12pt}
  let lead=fs*0.725
  let single=fs*0.15
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:if named and mode not in ("supplement",){authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:fs,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("main","complete")
  show selector(figure).or(table).or(raw).or(footnote.entry):set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:fs)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt,leading:lead)
  show heading:set block(above:lead+5pt,below:lead,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set math.equation(numbering:"(1)")
  let endcounter=counter("mp-endnotes")
  show footnote:f=>{
    endcounter.step()
    context {
      let mark=numbering("a",endcounter.get().first())
      [#super(mark)#pdf.artifact([#metadata((loc:f.location(),mark:mark,body:f.body))<mp-endnote>])]
    }
  }
  show footnote.entry:e=>context if not query(<mp-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<mp-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context {
    let own=here()
    let tc=counter("mp-table-notes")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context {
          let mark=numbering("a",tc.get().first())
          [#super(mark)#pdf.artifact([#metadata((owner:own,loc:f.location(),mark:mark,body:f.body))<mp-table-note>])]
        }
      }
      body
    }
    context for m in query(<mp-table-note>).filter(m=>m.value.owner==own){
      block(width:100%,above:3pt, text(size:fs, [#super(m.value.mark) #m.value.body]))
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let field(l,v)=if has(v){block(width:100%,[#strong(l) #v])}
  let sec(l,v,required:false)=if has(v) or required{heading(numbering:none,l);if has(v){v;parbreak()}}
  let title()=if has(meta.title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let details()={
    title()
    field([Article type:],(original:"Research Article",technical:"Technical Note",dataset:"Dataset Article",review:"Review Article",special:"Special Report",aapm:"AAPM Scientific Report",debate:"Point/Counterpoint",erratum:"Erratum").at(kind))
    if named{
      if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
      for (j,u) in orgs.enumerate(){field([#super(str(j+1))],u)}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));contacts=e.slice(0,calc.min(1,e.len()))}
      for a in contacts{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([Postal address:],g("correspondence_address",d:a.at("address",default:"")))}
      for a in authors{if a not in contacts{field([Email (#a.name):],a.at("email",default:""))};field([ORCID (#a.name):],a.at("orcid",default:""));field([Present address (#a.name):],a.at("present_address",default:""))}
      sec([Author Contribution Statement],s("author-contributions"),required:true)
      field([CRediT:],s("credit"))
      sec([Acknowledgments],s("acknowledgements"),required:true)
      field([Funding:],s("funding"))
      sec([Conflict of Interest Statement],if has(s("competing-interests")){s("competing-interests")}else if g("no_conflict",d:false){[The authors have no relevant conflicts of interest to disclose.]},required:true)
    }
  }
  let abs()={
    let parts=if kind=="dataset"{
      ((("abstract-purpose","abstract-objectives","abstract-background"),[Purpose]),(("abstract-acquisition","abstract-methods"),[Acquisition and Validation Methods]),(("abstract-data-format","abstract-results"),[Data Format and Usage Notes]),(("abstract-applications","abstract-conclusions"),[Potential Applications]))
    }else{((("abstract-background",),[Background]),(("abstract-purpose","abstract-objectives"),[Purpose]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))}
    let all=("abstract-background","abstract-purpose","abstract-objectives","abstract-acquisition","abstract-methods","abstract-data-format","abstract-results","abstract-applications","abstract-conclusions")
    let used=parts.map(x=>x.first()).flatten()
    if has(s("abstract")) or all.any(k=>has(s(k))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (ks,l) in parts{let v=ks.map(s).filter(has).join([ ]);if kind in ("original","technical","dataset") {field([#l:],v)}else if has(v){v;parbreak()}}
      for k in all.filter(k=>k not in used){if has(s(k)){s(k);parbreak()}}
      field([Clinical trial registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let body()={
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods","acquisition and validation methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=();let current=none
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    let method-note()={field([Ethical approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"));field([AI-assisted manuscript preparation:],safe("ai-disclosure"));field([Reporting guideline compliance:],s("reporting-compliance"))}
    let method-notes=("ethics","consent","consent-publication","ai-disclosure").any(k=>has(safe(k))) or has(s("reporting-compliance"))
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and current!=none{if current==1{method-note()};current=none}
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{if j==1 and method-notes{heading[Methods];emit(j);method-note()}else{emit(j,head:true)};done.push(j)}}
        x;if i not in done{emit(i);done.push(i)};current=i
      }else{x}
    }
    if current==1{method-note()}
    for i in range(parts.len()){if i not in done{if i==1 and method-notes{heading[Methods];emit(i);method-note()}else{emit(i,head:true)}}}
    sec([Data Format and Usage Notes],s("data-format"));sec([Potential Applications],s("potential-applications"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none,[References]);if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,above:lead+5pt,below:lead,strong([Appendix #numbering("A",calc.max(1,counter(heading).get().first())). #h.body]))
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  let endnotes()=context {
    let items=query(<mp-endnote>)
    if items.len()>0{heading(numbering:none,[Footnotes]);for item in items{block(width:100%,[#super(item.value.mark) #item.value.body])}}
  }
  let supplement()={title();sec([Supporting Material],s("supplementary"));if mode=="supplement"{refs()}}
  if mode=="title"{details();return}
  if mode=="cover"{if named{details();sec([Cover letter],s("cover-letter"))}else{title()};return}
  if mode=="supplement"{supplement();endnotes();return}
  if named{details();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}else{title()}
  abs();body()
  sec([Data Availability Statement],safe("data-availability"));field([Permissions:],safe("permission-to-reproduce"))
  sec([List of Abbreviations],s("abbreviations"))
  sec([Tables],s("tables"));sec([Figures],s("figures"));sec([Figure legends],s("figure-legends"));appendix()
  refs();endnotes()
  if mode=="complete"{if has(s("supplementary")){pagebreak(weak:true);supplement()};if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],s("cover-letter"))}}
  else{
    if has(s("supplementary")){[Supporting material is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
  }
}
