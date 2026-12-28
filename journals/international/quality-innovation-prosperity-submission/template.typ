#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("export_part",default:"manuscript")
  let type-name=meta.at("article_type",default:"Research article")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),
    header:context grid(columns:(1fr,5fr,1fr),align:(left,center,right),counter(page).display("1"),text(size:11pt,weight:"bold",[QUALITY INNOVATION PROSPERITY]),[]),
    footer:align(center,text(size:11pt,[ISSN 1338-984X (online)])))
  set text(font:("Times New Roman",)+latin-serif,size:13pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:1.95pt,spacing:7.95pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1pt)
  show heading.where(level:1):upper
  show heading.where(level:1):set block(width:100%,above:28pt,below:7pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:18pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"regular")
  show heading.where(level:3):set block(width:100%,above:9pt,below:7pt,sticky:true)
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set heading(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:13pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure.caption.where(position:top):set align(left)
  show figure.caption.where(position:bottom):set align(center)
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table:set text(size:13pt)
  show table:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let declared(key,status,no-text:[None])={
    if has(s(key)){s(key)}
    else if g(status)=="none"{no-text}
    else if g(status)=="not-applicable"{[Not applicable]}
  }
  let title-field(label,body)={
    block(width:100%,above:6.5pt,below:3pt,sticky:true,text(size:11.5pt,weight:"bold",label))
    if has(body){body;parbreak()}
  }
  let title-page()={
    set page(paper:"a4",margin:(left:25mm,right:25mm,top:65pt,bottom:60pt),header:none,footer:context align(right,text(size:8.5pt,[Quality Innovation Prosperity | Title page | #counter(page).display("1")])))
    set text(size:11pt)
    set par(justify:false,leading:1.65pt,spacing:1.65pt)
    block(width:100%,sticky:true,text(size:16pt,weight:"bold",[Title page]))
    title-field([Title of the paper],meta.title)
    title-field([Article type and word count],[#type-name#if has(g("word_count")){[; #g("word_count") words]}])
    title-field([Authors],[])
    if authors.len()>0{
      set text(size:10pt)
      show table:set text(size:10pt)
      table(columns:(.95fr,1.55fr,1.25fr,1.25fr),stroke:.5pt,inset:4pt,align:left+top,
        table.header([*Name*],[*Affiliation and country*],[*ORCID iD*],[*E-mail*]),
        ..authors.map(a=>(a.name,a.at("affiliation",default:""),a.at("orcid",default:""),a.at("email",default:""))).flatten())
    }
    title-field([Corresponding author],authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if has(a.at("email",default:"")){[, #a.email]}]).join("; "))
    title-field([Author contributions],if named{declared("author-contributions","contrib_status",no-text:[Not applicable])}else{[]})
    title-field([Funding],if named{declared("funding","funding_status",no-text:[This research received no external funding.])}else{[]})
    title-field([Conflicts of interest],if named{declared("competing-interests","conflict_status",no-text:[The authors declare no conflict of interest.])}else{[]})
    title-field([Data availability],if named{declared("data-availability","data_status",no-text:[Not applicable])}else{[]})
    title-field([Research involving people],if named{declared("ethics-statement","ethics_status",no-text:[Not applicable])}else{[]})
    title-field([Use of AI tools],if named{declared("ai-declaration","ai_status",no-text:[No AI tools were used.])}else{[]})
    title-field([Previous publication and preprints],if named{declared("preprint","preprint_status")}else{[]})
    title-field([Material from other sources],if named{declared("material-permissions","materials_status")}else{[]})
    title-field([Acknowledgements],if named{declared("acknowledgements","ack_status")}else{[]})
    title-field([Confirmation],if meta.at("confirm_submission",default:false){[The paper has not been published and is not under consideration elsewhere. All authors have approved the paper and agree to its submission to Quality Innovation Prosperity.]}else{[]})
  }
  let fields=(("abstract-purpose","Purpose"),("abstract-methodology","Methodology/Approach"),("abstract-findings","Findings"),("abstract-limitations","Research Limitation/Implication"),("abstract-originality","Originality/Value of paper"))
  let field(title,key,numbered:false)=if has(s(key)){heading(numbering:if numbered{"1.1"}else{none},title);s(key)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    s("appendix")
  }
  if mode=="title-page" {title-page()}
  else if mode=="supplement" {
    align(center,text(size:16pt,weight:"bold",[Supplementary material]))
    align(center,meta.title)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:n=>[(S#n)])
    s("supplementary")
  } else {
    if mode=="complete"{title-page();pagebreak()}
    block(width:100%,sticky:true,above:0pt,below:14pt,align(center,text(size:16pt,weight:"bold",meta.title)))
    if named and mode=="manuscript" and authors.len()>0 {
      align(center,authors.map(a=>a.name).join(", "))
    }
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      block(width:100%,above:28pt,below:7pt,sticky:true,text(size:14pt,weight:"bold",[ABSTRACT]))
      s("abstract")
      for (k,l) in fields{if has(s(k)){parbreak();[#strong(l): #s(k)]}}
    }
    [*Article type:* #type-name]
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join("; ")]}
    if has(g("jel_codes")){parbreak();[*JEL codes:* #g("jel_codes")]}
    let areas=(g("research_area"),g("research_area2")).filter(a=>a not in ("",none,"not-selected","none")).dedup()
    if areas.len()>0{parbreak();[*Research Areas:* #areas.join("; ")]}
    field([Introduction],"introduction",numbered:true)
    s("body")
    field([Conclusion],"conclusion",numbered:true)
    if named and mode=="manuscript"{
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none,[ACKNOWLEDGEMENTS])
        s("funding")
        s("acknowledgements")
      }
    }
    if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
      heading(numbering:none,[REFERENCES])
      s("bib_manual")
      oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"hanging",hanging-indent:0pt,leading:1.95pt,entry-spacing:7.95pt)
    }
    if named and mode=="manuscript" {
      if authors.len()>0{
        heading(numbering:none,[ABOUT THE AUTHORS])
        for a in authors{
          block(width:100%,[#a.name#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}#if has(a.at("affiliation",default:"")){[ – #a.affiliation]}#if has(a.at("email",default:"")){[, e-mail: #a.email]}])
        }
      }
      field([AUTHOR CONTRIBUTIONS],"author-contributions")
      field([CONFLICTS OF INTEREST],"competing-interests")
      field([DATA AVAILABILITY],"data-availability")
      field([RESEARCH INVOLVING PEOPLE],"ethics-statement")
      field([DISCLOSURE OF ARTIFICIAL INTELLIGENCE ASSISTANCE],"ai-declaration")
      field([PREVIOUS PUBLICATION AND PREPRINTS],"preprint")
      field([MATERIAL FROM OTHER SOURCES],"material-permissions")
    }
    appendix()
    if has(s("supplementary")){
      if mode=="complete"{
        heading(numbering:none,[Supplementary material])
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        show figure.where(kind:image):set figure(numbering:"S1")
        show figure.where(kind:table):set figure(numbering:"S1")
        set math.equation(numbering:n=>[(S#n)])
        s("supplementary")
      }else{block(width:100%,above:13pt,[Supplementary material is submitted separately. Select Supplementary material under Export part.])}
    }
  }
}
