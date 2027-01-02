#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-aff=authors.map(affiliations).flatten().dedup()
  set document(title:title,author:if mode in ("manuscript","complete","title","cover"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",columns:2,margin:(inside:66.9pt,outside:74.8pt,top:26mm,bottom:55mm),numbering:"1",number-align:bottom+center,footer-descent:20pt)
  set columns(gutter:8mm)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:15pt,all:false),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)):h=>emph([#h.body. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,text(size:8pt,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ])))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(leading:1.5pt,spacing:2pt,first-line-indent:0pt)
  show table:set text(size:8pt)
  set figure(gap:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:7pt)
  show footnote.entry:set par(leading:1pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<jcss-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jcss-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jcss-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<jcss-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,text(size:8pt,[#super(e.mark) #e.body]))
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:17pt,t)))}
  let ident()={
    set par(first-line-indent:0pt,leading:3pt,spacing:5pt,justify:false)
    if authors.len()>0{
      align(center,block(width:100%,text(size:12pt,authors.map(a=>[
        #a.name#if affiliations(a).len()>0{super(affiliations(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}
      ]).join(", "))))
      for (i,a) in all-aff.enumerate(){align(center,text(size:11pt,[#super(str(i+1)) #a]));parbreak()}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author: #a.name#if has(a.at("email",default:"")){[: #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (lab,key) in (("ORCID","orcid"),("Department","department"),("Location","location"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x){block([#lab: #x])}
        }
      }
    }
    if has(g("google_scholar_profiles")) or authors.len()>0{block(sticky:true,strong[Google Scholar profiles]);for line in str(g("google_scholar_profiles")).split("\n"){if has(line){block(line)}}}
    sect("Group authorship","group-authorship")
    sect("Author note","author-note")
    sect("Contact details","contact-details")
  }
  let abstract()={
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
    if available("abstract"){block(width:100%,above:4pt,sticky:true,align(center,strong[Abstract]));s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:5pt,text(size:8pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))}
  }
  let front()={
    set par(first-line-indent:0pt,leading:4pt,spacing:5pt,justify:false)
    show footnote:f=>[ (#f.body)]
    v(18pt)
    title-block()
    if named{ident()}
    block(width:100%,inset:(x:24pt),abstract())
    if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
    v(6pt)
  }
  let data-statement()={
    let key=if named and available("data-availability"){"data-availability"}else{"data-availability-blind"}
    if available(key){sect("Data availability",key)}
    else if g("article_type",d:"research")=="research" and available("body"){heading(numbering:none)[Data availability]}
  }
  let private()={
    heading(numbering:none)[Statements and Declarations]
    heading(level:2,numbering:none)[Competing interests]
    if available("conflicts"){s("conflicts")}
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Author contributions","author-contributions")
    data-statement()
    sect("Use of generative AI","ai-declaration")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:10pt)}
    else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];content}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement(captions:true)={
    title-block(t:[Supplementary information])
    title-block()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    if captions{sect("Supplementary file captions","supplementary-caption")}
  }
  let review-suggestions()=if named{
    if has(g("handling_editor")){block([Suggested handling editor: #g("handling_editor")])}
    if has(g("suggested_reviewers")){block(sticky:true,strong[Suggested reviewers]);block(g("suggested_reviewers"))}
  }
  if mode=="title"{set page(columns:1);title-block();if named{ident();sect("Acknowledgments","acknowledgements");sect("Funding","funding");private()}}
  else if mode=="cover"{set page(columns:1);title-block(t:[Cover letter]);title-block();if named{ident();review-suggestions();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{set page(columns:1);supplement();refs()}
  else{
    context{
      let f=front()
      if measure(f,width:160mm).height>175mm{
        set page(columns:1)
        f
        pagebreak(weak:true)
      }else{place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,f))}
    }
    if available("body"){oni-run-in-headings(s("body"),levels:(4,5))}
    sect("Tables","tables")
    sect("Figures","figures")
    appendix()
    sect("Additional figure captions","figure-legends")
    if named and (authors.len()>0 or available("body") or ("conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","data-availability-blind","ai-declaration").any(available)){private()}else if not named{
      data-statement()
      sect("Competing interests","conflicts-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
    sect("Supplementary file captions","supplementary-caption")
    refs()
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);set page(columns:1);supplement(captions:false)}
      if named{review-suggestions();sect("Cover letter","cover-letter")}
    }else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if named and (available("cover-letter") or has(g("handling_editor")) or has(g("suggested_reviewers"))){block([The cover letter accompanies the submission separately.])}
    }
  }
}
