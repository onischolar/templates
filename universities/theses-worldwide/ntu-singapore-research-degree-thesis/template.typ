#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let title=meta.title
  let lang=str(get("lang",d:"en")).split("-").first()
  let cn=lang=="zh"
  let tr(en,zh)=if cn{zh}else{en}
  let degree=if get("degree",d:"Doctor of Philosophy")=="Other"{get("degree_other")}else{get("degree",d:"Doctor of Philosophy")}
  let school=get("school")
  let yr=get("year")
  let advisor=if named{get("supervisor")}else{""}
  let outer=get("print_cover",d:"no")=="yes"
  let double=get("printing",d:"single")=="double"
  let hidden=get("signing_folios",d:"roman")=="hidden"
  let multi=get("appendix_mode",d:"single")=="multiple"
  let lead=if get("line_spacing",d:"1.5")=="2"{15.6pt}else{6pt}
  let ai=get("ai_use",d:"unspecified")
  let published=get("authorship",d:"unspecified")
  let full=filled(s("body")) or filled(s("abstract")) or filled(s("abstract_en")) or filled(s("bibliography")) or filled(s("appendix"))
  let have=full or filled(candidate)
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,tr([Continued],[续表]));v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Research Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:1in,right:1in,top:1in,bottom:1in),header:none,footer:none,numbering:none,footer-descent:21pt)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  let centered(b,size:14pt,bold:true,lang:"en")=align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},lang:lang,b))
  let emblem(w)=if filled(s("emblem")){
    show figure:it=>it.body
    align(center,block(width:w,s("emblem")))
  }else{v(42mm)}
  if outer and have{
    v(5mm)
    emblem(124mm)
    v(1fr)
    centered(upper(title),size:16pt,lang:lang)
    v(1fr)
    if filled(candidate){centered(upper(candidate))}
    v(1fr)
    if filled(school){centered(upper(school))}
    v(1fr)
    if filled(yr){centered(str(yr))}
    v(22mm)
    pagebreak(weak:true)
  }
  v(5mm)
  centered(upper(title),size:16pt,lang:lang)
  if not outer and filled(s("emblem")){v(7mm);emblem(72mm)}
  v(1fr)
  if filled(candidate){centered(upper(candidate),size:14pt)}
  v(1fr)
  if filled(school){centered(school)}
  v(1fr)
  centered([A thesis submitted to the Nanyang Technological University],size:16pt,bold:false)
  centered([in partial fulfilment of the requirement for the degree of],size:16pt,bold:false)
  if filled(degree){centered(degree,size:16pt,bold:false)}
  v(1fr)
  if filled(yr){centered(str(yr),size:14pt,bold:false)}
  v(26mm)
  let bm=3.7cm
  let em=1in
  let m=if double{(inside:bm,outside:em,top:1in,bottom:1in)}else{(left:bm,right:em,top:1in,bottom:1in)}
  let offset=(bm - em)/2
  let center-folio(b)=context align(center,move(dx:if double and calc.rem(here().page(),2)==0{offset}else{-offset},b))
  // Keep the three official preliminary signed forms semantic and printable.
  if have{
    if not hidden{counter(page).update(1)}
    pagebreak(weak:true)
    set page(margin:m,numbering:if hidden{none}else{"i"},footer:if hidden{none}else{context center-folio(numbering("i",here().page() - if outer{1}else{0}))})
    set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt)
    set par(first-line-indent:0pt,justify:false,leading:12pt,spacing:12pt)
    set heading(numbering:none)
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(above:12pt,below:12pt,sticky:true)
    show heading:set par(first-line-indent:0pt,justify:false)
    let form-title(b)=align(center,heading(numbering:none,outlined:false,b))
    let signature(date,person,slotname)={
      v(12mm)
      grid(columns:(1fr,1fr),column-gutter:20mm,align:center+bottom,{
        set par(leading:3pt,spacing:3pt)
        if filled(date){date}
        line(length:47mm,stroke:.5pt)
        [Date]
      },{
        set par(leading:3pt,spacing:3pt)
        if filled(s(slotname)){
          show figure:it=>it.body
          block(width:48mm,s(slotname))
        }else{v(15mm)}
        line(length:47mm,stroke:.5pt)
        if filled(person){person;linebreak()}
        [Signature]
      })
    }
    if filled(candidate){
      form-title([Statement of Originality])
      if filled(s("declaration")){s("declaration")}else{
        [I certify that the research in this thesis is original, contains no plagiarised material, and has not been submitted to another university or institution for a higher degree.]
      }
      {
        v(4mm)
        block(strong(underline([Disclosure on AI Use:])),below:8pt)
        if filled(s("ai_disclosure")){s("ai_disclosure")}else{
          if ai=="none"{
            [(A) No generative AI or AI-assisted tool was used to prepare this thesis.]
          }
          if ai in ("writing","both"){
            [(B) #if filled(get("ai_tool")){get("ai_tool");[ was used]}else{[An AI-assisted tool was used]} to improve the presentation of this thesis#if filled(get("ai_purpose")){[, #get("ai_purpose")]}. I complied with NTU’s GenAI research policy, reviewed and edited the content, and take responsibility for it.]
          }
          if ai in ("method","both"){
            if ai=="both"{parbreak()}
            [(C) #if filled(get("ai_tool")){get("ai_tool");[ was used]}else{[An AI-assisted tool was used]} as part of the research design or methods. Its use is described in the Methods section. I complied with NTU’s GenAI research policy.]
          }
        }
      }
      signature(get("student_date"),candidate,"student_signature")
      pagebreak(weak:true)
      form-title([Supervisor Declaration Statement])
      if filled(s("supervisor_declaration")){s("supervisor_declaration")}else{
        [I have reviewed this thesis for originality and clarity and consider it ready for examination. To the best of my knowledge, the candidate carried out the research and writing except as credited in the authorship attribution statement. I confirm adherence to NTU research ethics and integrity standards and honest, unbiased presentation of data.]
      }
      signature(get("supervisor_date"),advisor,"supervisor_signature")
      pagebreak(weak:true)
      form-title([Authorship Attribution Statement])
      if filled(s("authorship_attribution")){
        if published=="published"{[(B)];parbreak()}
        s("authorship_attribution")
      }else if published=="none"{
        [(A) No material in this thesis comes from peer-reviewed journal papers or accepted conference papers on which I am an author.]
      }else if published=="published"{
        [(B) This thesis incorporates previously published or accepted material, with its sources and each co-author’s contribution set out below.]
        if filled(s("publications")){s("publications")}
      }
      signature(get("student_date"),candidate,"attribution_signature")
    }
    if full{
      if hidden{
        counter(page).update(0)
        pagebreak(weak:true)
        [#metadata("roman-start") <ntu-roman-start>]
      }
      set page(numbering:"i",footer:context {
        let start=if hidden{query(<ntu-roman-start>)}else{()}
        let num=if hidden and start.len()>0{here().page() - start.first().location().page() + 1}else{here().page() - if outer{1}else{0}}
        center-folio(numbering("i",num))
      })
      set text(font:if cn{zh-serif}else{latin-serif},lang:lang,size:12pt,top-edge:12pt)
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      show heading:set block(above:lead,below:lead,sticky:true)
      let front(b,content,listed:true)={
        pagebreak(weak:true)
        {
          show heading.where(level:1):set align(center)
          heading(numbering:none,outlined:listed,b)
        }
        content
      }
      if named and filled(s("acknowledgements")){
        front(tr([Acknowledgements],[致谢]),s("acknowledgements"))
      }
      front(tr([Table of Contents],[目录]),{
        set par(first-line-indent:0pt,leading:0pt,spacing:6pt,justify:false)
        show outline.entry.where(level:1): e=>if e.element.func()==heading and e.element.supplement==tr([Appendix],[附录]){
          block(width:100%,link(e.element.location(),{
            tr([Appendix],[附录])
            if e.element.numbering!=none{h(.3em);e.prefix()}
            h(.4em)
            e.body()
            box(width:1fr,repeat[.])
            e.page()
          }))
        }else{e}
        outline(title:none,depth:4,target:heading.where(outlined:true))
      },listed:false)
      if filled(s("abstract")){front(tr([Summary],[摘要]),s("abstract"))}
      if cn and filled(s("abstract_en")){
        {
          set text(font:latin-serif,lang:"en")
          front([Summary (English)],s("abstract_en"))
        }
      }
      context{
        if query(figure.where(kind:table)).len()>0{
          front(tr([List of Tables],[表目录]),{
            set par(first-line-indent:0pt,leading:0pt,spacing:6pt,justify:false)
            outline(title:none,target:figure.where(kind:table))
          })
        }
        if query(figure.where(kind:image)).len()>0{
          front(tr([List of Figures],[图目录]),{
            set par(first-line-indent:0pt,leading:0pt,spacing:6pt,justify:false)
            outline(title:none,target:figure.where(kind:image))
          })
        }
      }
      if filled(s("abbreviations")){front(tr([List of Abbreviations],[缩略语表]),s("abbreviations"))}
      if filled(s("symbols")){front(tr([List of Symbols],[符号表]),s("symbols"))}
      counter(page).update(0)
      pagebreak(weak:true)
    }
  }
  set page(margin:m,numbering:if full{"1"}else{none},footer:if full{context center-folio(counter(page).display("1"))}else{none})
  set text(font:if cn{zh-serif}else{latin-serif},lang:lang,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:36pt,justify:false,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set table(align:left+top,inset:(left:4pt,right:4pt,top:3pt,bottom:7pt))
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  let reset()={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if filled(s("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>{
      reset()
      align(center,text(size:14pt,top-edge:14pt,weight:"bold",[ #tr([Chapter],[第]) #counter(heading).display("1") #if cn{[章]} ]))
      v(4pt)
      align(center,text(size:14pt,top-edge:14pt,weight:"bold",it.body))
    }
    s("body")
  }
  if filled(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:if multi{"A.1.1"}else{none},supplement:tr([Appendix],[附录]))
    set figure(numbering:n=>[#if multi{counter(heading).display("A")}else{[A]}.#n])
    set math.equation(numbering:n=>[(#if multi{counter(heading).display("A")}else{[A]}.#n)])
    show heading.where(level:1):it=>{
      reset()
      align(center,text(size:14pt,weight:"bold",top-edge:14pt,[#tr([Appendix],[附录])#if multi{[ #counter(heading).display("A")]}]))
      align(center,text(size:14pt,weight:"bold",top-edge:14pt,it.body))
    }
    s("appendix")
  }
  if filled(s("bibliography")){
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,tr([References],[参考文献]))
    }
    set par(first-line-indent:0pt,leading:0pt,spacing:6pt,justify:false)
    render-bib(s("bibliography"),hanging-indent:18pt)
  }
}
