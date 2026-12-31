#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let article=g("article_type",d:"research")
  let empirical=article in ("research","brief") or (article=="methodology" and meta.at("empirical_methodology",default:true))
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  let runwords=upper(if has(g("running_title")){g("running_title")}else{title}).split(" ")
  let n=range(runwords.len()+1).filter(i=>i==0 or runwords.slice(0,i).join(" ").len()<=50).last(default:0)
  let run=if n==0{""}else{runwords.slice(0,n).join(" ")}
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context{grid(columns:(1fr,auto),column-gutter:12pt,run,str(counter(page).get().first()))})
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<affsci-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("affsci-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<affsci-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<affsci-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details()={
    if authors.len()>0{
      let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let all=authors.map(affs).flatten().dedup()
      align(center,{
        let names=authors.map(a=>[#a.name#if all.len()>1 and affs(a).len()>0{super(affs(a).map(x=>str(all.position(v=>v==x)+1)).join(","))}])
        block(names.join([, ],last:if names.len()>2{[, and ]}else{[ and ]}))
        for (i,u) in all.enumerate(){block([#if all.len()>1{super(str(i+1))}#u])}
      })
      heading(numbering:none)[Author Note]
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author: #a.name])}
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x){block([#lab: #x])}
        }
      }
    }
    sect("Group authorship","group-authorship")
    sect("Author note","author-note")
    sect("Contact details","contact-details")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
  }
  let transparency()={
    let entries=(("Data availability","data-availability"),("Research materials availability","materials-availability"),("Code availability","code-availability"),("Study preregistration","study-preregistration"),("Analysis plan preregistration","analysis-preregistration"))
    for (label,key) in entries{
      let k=if named{key}else{key+"-blind"}
      if available(k) or (empirical and (available("body") or available("abstract"))){
        heading(level:2,numbering:none,label)
        s(k)
        parbreak()
      }
    }
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:15.6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{
      heading(numbering:none)[Appendix A]
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      set figure(numbering:n=>"A"+str(n))
      set math.equation(numbering:n=>"(A"+str(n)+")")
      content
    }
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          set figure(numbering:n=>letter+str(n))
          set math.equation(numbering:n=>"("+letter+str(n)+")")
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  let declarations()={
    if empirical and (available("body") or available("abstract")) or ("conflicts","ethics","consent-participate","consent-publication","author-contributions","ai-declaration","data-availability","materials-availability","code-availability","study-preregistration","analysis-preregistration","data-availability-blind","materials-availability-blind","code-availability-blind","study-preregistration-blind","analysis-preregistration-blind").any(available){
      heading(numbering:none)[Declarations]
    }
    let decl(t,k)=if available(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    if named{
      decl("Competing interests","conflicts")
      decl("Ethics approval","ethics")
      decl("Consent to participate","consent-participate")
      decl("Consent for publication","consent-publication")
      decl("Author contributions","author-contributions")
      decl("Use of generative AI","ai-declaration")
    }else{
      decl("Competing interests","conflicts-blind")
      decl("Use of generative AI","ai-declaration-blind")
    }
    transparency()
  }
  if mode=="title"{title-block();if named{author-details()}}
  else if mode=="abstract"{title-block();abstract()}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named and (authors.len()>0 or ("author-note","contact-details","acknowledgements","funding","group-authorship").any(available)){
      author-details()
      if available("body") or available("abstract"){pagebreak(weak:true)}
    }
    abstract()
    if available("abstract") and available("body"){pagebreak(weak:true);title-block()}
    {
      show heading.where(level:1):h=>if h.body==[Introduction]{none}else{h}
      oni-run-in-headings(s("body"),levels:(4,5))
    }
    sect("Tables","tables")
    sect("Figures","figures")
    sect("Additional figure captions","figure-legends")
    declarations()
    if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
