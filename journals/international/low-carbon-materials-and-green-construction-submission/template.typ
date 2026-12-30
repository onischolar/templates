#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4pt,spacing:5pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:14pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  set table(align:left+top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:it=>context{
    let mark=if it.numbering==none{[]}else{strong[#it.supplement #it.counter.display(it.numbering)]}
    block(width:100%,sticky:it.position==top,align(left,[#if mark!=[]{mark;h(.7em)}#it.body]))
  }
  show footnote.entry:e=>context if not query(<lmgc-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("lmgc-table-note")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<lmgc-table-note>]
        }
      }
      body
    }
    context for m in query(<lmgc-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    p.translated
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let sec(label,k,required:false)=if required or has(s(k)){
    heading(numbering:none,label)
    if has(s(k)){s(k);parbreak()}
  }
  let identity()=if named and people.len()>0{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let affs=people.map(units).flatten().dedup()
    block(width:100%,sticky:true,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      if a.at("corresponding",default:false){block([*Corresponding author:* #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}])}
      if has(a.at("email",default:"")) and not a.at("corresponding",default:false){block([#a.name: #link("mailto:"+a.email,a.email)])}
      if has(a.at("orcid",default:"")){block([#a.name, ORCID: #a.orcid])}
      if has(a.at("present_address",default:"")){block([#a.name, present address: #a.present_address])}
    }
    if has(m("correspondence_address")){block([Correspondence address: #m("correspondence_address")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let safe(k)=if named{k}else{k+"-blind"}
  if mode=="cover-letter"{
    title();identity();sec([Cover letter],"cover-letter");return
  }
  if mode=="supplement"{
    block(strong[Low-carbon Materials and Green Construction])
    title();identity()
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    sec([Supplementary information],"supplement")
    if has(s("supplement")){refs()}
    return
  }
  if has(m("article_type")){block(m("article_type"))}
  title();identity()
  if named{sec([Acknowledgements],"acknowledgements")}
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  s("body");s("figures");s("tables")
  appendix()
  if mode!="complete" and has(s("supplement")){[Supplementary information is supplied separately.];parbreak()}
  sec([Supplementary information],"supplement-information")
  heading(numbering:none)[Statements and Declarations]
  let statement(label,k,required:false)=if required or has(s(k)){
    heading(level:2,numbering:none,label)
    if has(s(k)){s(k);parbreak()}
  }
  if named{statement([Funding],"funding")}
  statement([Competing interests],safe("competing-interests"),required:true)
  if not has(s(safe("competing-interests"))) and m("no_conflict",d:false){[The authors declare that they have no competing interests.];parbreak()}
  statement([Ethics approval],safe("ethics"))
  statement([Consent],safe("consent"))
  statement([Data availability statement],safe("data-availability"),required:true)
  statement([Materials availability],safe("materials-availability"))
  statement([Code availability],safe("code-availability"))
  if named{statement([Author contributions],"author-contributions")}
  statement([AI disclosure],safe("ai-declaration"))
  refs()
  if mode=="complete"{
    {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      sec([Supplementary information],"supplement")
    }
    if named{sec([Cover letter],"cover-letter")}
  }
}
