#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let kind=g("article_type",d:"quantitative")
  let named=not meta.is_blind and mode in ("manuscript","revised","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  let paragraph-gap=8.7pt
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set table(inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables")
  show footnote.entry:e=>context{if mode not in ("figures","tables") and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=if n<=4{("†","‡","§","¶").at(n - 1)}else{("†","‡","§","¶").at(calc.rem(n - 1,4))*calc.ceil(n/4)}
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true);heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let quals=g("author_qualifications").split(regex("; *"))
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.enumerate().map(((i,a))=>[#strong(a.name)#if has(quals.at(i,default:"")){[ #quals.at(i)]}#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    let labels=(introduction:"Introduction",objective:"Objective",methods:"Methods",design:"Design",setting:"Setting",participants:"Participants",interventions:"Interventions",outcomes:"Main outcome measures",results:"Results",findings:"Findings",discussion:"Discussion",conclusion:"Conclusion",aims:"Aims","context":"Context",sources:"Sources",approach:"Approach",problem:"Problem",measures:"Key measures for improvement",strategies:"Strategies for change",effects:"Effects of change",lessons:"Lessons learnt")
    let order=if kind=="review"{("introduction","objective","design","findings","discussion","conclusion")}else if kind=="qualitative"{("objective","setting","participants","design","results","conclusion")}else if kind=="policy"{("aims","context","sources","approach","conclusion")}else if kind=="commentary"{("aims","context","approach","conclusion")}else if kind=="quality"{("problem","setting","measures","strategies","effects","lessons")}else{("objective","methods","design","setting","participants","interventions","outcomes","results","conclusion")}
    let parts=(order+labels.keys().filter(k=>k not in order)).map(k=>(if k=="conclusion" and kind in ("quantitative","short","policy"){"Conclusions"}else{labels.at(k)},"abstract-"+k))
    if present("abstract") or parts.any(p=>present(p.at(1))){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      for (label,k) in parts{if present(k){block([#strong(label): #s(k)])}}
      if present("abstract"){s("abstract")}
      if present("trial-registration"){parbreak();s("trial-registration")}
    }else if present("trial-registration"){section("Trial registration","trial-registration")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let summary()={
    for (label,k) in (("What is already known on this subject?","what-known"),("What this paper adds","what-adds")){
      if present(k) or (kind in ("quantitative","qualitative","review","short","policy","quality") and present("body")){
        block(width:100%,stroke:0.5pt,inset:8pt,above:8pt,below:8pt,{strong(label);parbreak();s(k)})
      }
    }
    section("Practitioner Points","practitioner-points")
  }
  let appendix()=if present("appendix"){
    pagebreak(weak:true)
    let doc=s("appendix")
    let nodes=doc.fields().at("children",default:(doc,))
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    if not nodes.any(h=>h.func()==heading and h.fields().at("depth",default:1)==1){heading[Additional material]}
    doc
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(alt:none):set figure(alt:"Description not supplied.")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(v=>has(v))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:if f.kind==table{(f.at("alt",default:none),).filter(v=>has(v) and v!="Description not supplied." and v!=number-text(if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}))}else{descriptions}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,[Table #n #if mode=="revised"{[is supplied separately.]}else{[appears after the references.]}]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{
        if f.kind==image{let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))};[#metadata((kind:image,n:n,title:if f.caption==none{none}else{f.caption.body},supplement:f.supplement,body:[],note:none,translated:none,footnotes:[]))<submission-art>]}
        f
      }
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table #if mode=="revised"{[is supplied separately.]}else{[appears after the references.]}]))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let artwork(kind, separate:false,captions-only:false)=context{
    for (i,r) in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if not captions-only and (not separate or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:if kind==table{15.6pt}else{lead})
      if r.n!=none{
        block(width:100%,sticky:true,below:8pt,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,sticky:true,below:8pt,emph(r.title))}
      }
      if not captions-only and kind==table{table-body(r.body)}else if not captions-only{
        set figure(numbering:none,alt:if has(r.alt){r.alt}else{"Figure"})
        oni-figure(r.body,kind:image,caption:none)
      }
      r.translated
      r.note
      r.footnotes
    }
  }
  let main-text()={s("body");s("figures");s("tables")}
  let title-block()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let author-statements()={
    if present("acknowledgements") or present("ai-declaration") or g("no_ai",d:false){heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak();if present("ai-declaration"){s("ai-declaration")}else if g("no_ai",d:false){[No generative AI was used.]};parbreak()}
    section("Funding","funding")
    section("Author contributions (CRediT)","author-contributions")
    section("Disclosure","disclosure")
    section("Contributors and sources","contributors-sources")
    for (label,k) in (("Data availability","data-availability"),("Conflict of interest","conflicts"),("Consent for publication","consent-publication"),("Permissions","permissions")){
      if present(k){section(label,k)}
      else if k=="conflicts" and g("no_conflicts",d:false){heading(numbering:none,label);[No conflicts of interest declared.];parbreak()}
    }
    section("Author information","biography")
  }
  if mode in ("figures","tables"){
    title(t:if mode=="figures"{[Figures]}else{[Tables]})
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode=="figures")
    artwork(if mode=="figures"{image}else{table},separate:true)
    if mode=="figures"{section("Figure captions","figure-legends")}else{section("Table captions","table-legends")}
  }else if mode=="title"{
    title-block()
    if named{identity();author-statements()}
  }else if mode=="cover"{
    title-block()
    if named{identity();section("Cover Letter","cover-letter")}
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");section("Notes","notes");refs()
  }else{
    title-block()
    if named{
      identity()
      if mode=="complete"{author-statements()}
      if present("body") or present("abstract"){pagebreak(weak:true);title()}
    }
    abstract()
    summary()
    capture({main-text();appendix()},tables:true,images:mode=="revised")
    section("Abbreviations","abbreviations")
    section("PRISMA statement","prisma-statement")
    if named{section("Ethics approval","ethics");section("Consent","consent")}
    if named and mode!="complete" {
      if present("ai-declaration"){section("Acknowledgements — AI disclosure","ai-declaration")}else if g("no_ai",d:false){heading(numbering:none)[Acknowledgements — AI disclosure];[No generative AI was used.]}else if present("body"){heading(numbering:none)[Acknowledgements — AI disclosure]}
      if ("acknowledgements","funding","conflicts","data-availability","ethics","consent","consent-publication","ai-declaration","biography","author-contributions","disclosure","contributors-sources").any(present) or g("no_conflicts",d:false){
        notice("Author declarations and acknowledgments are supplied on the separate title page.","作者声明和致谢随独立题页另交。","作者聲明和致謝隨獨立題頁另交。")
      }
    }
    else if not named{
      section("Competing interests","conflicts-blind")
      section("Funding","funding-blind")
      section("Availability of data and materials","data-availability-blind")
      section("Ethical considerations","ethics-blind")
      section("Consent to participate","consent-blind")
      section("Consent for publication","consent-publication-blind")
      if present("ai-declaration-blind"){section("Acknowledgements — AI disclosure","ai-declaration-blind")}else if g("no_ai",d:false){heading(numbering:none)[Acknowledgements — AI disclosure];[No generative AI was used.]}else if present("body"){heading(numbering:none)[Acknowledgements — AI disclosure]}
    }
    context{if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure captions];artwork(image,captions-only:true);s("figure-legends")}}
    section("Table captions","table-legends")
    if mode=="complete"{
      section("Supplementary material","supplement")
      if named{section("Cover Letter","cover-letter")}
    }else{
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
    }
    section("Notes","notes")
    refs()
    if mode!="revised"{artwork(table)}
  }
}
