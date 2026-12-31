#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let form=meta.at("export_part",default:"manuscript")=="alt-form"
  let lines=meta.at("line_numbers",default:"yes")=="yes" and not form
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",flipped:form,margin:if form{(left:20mm,right:25mm,top:22.5mm,bottom:15mm)}else{25mm},numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if lines
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:23pt,below:15.6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt)
  let app-eq(i)=[(#numbering("A",counter(heading).get().first())#i)]
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      let i=counter(math.equation).at(e.location()).first()
      let v=if e.numbering==app-eq{[(#numbering("A",counter(heading).at(e.location()).first())#i)]}else{numbering(e.numbering,i)}
      link(it.target,[Eq. #v])
    }else{it}
  }
  let sec(t,k,num:false)=if has(s(k)){heading(level:1,numbering:if num{"1.1"}else{none},t);s(k)}
  let front()={
    block(width:100%,text(size:14pt,weight:"bold",meta.title))
    for a in au{
      block(width:100%,{
        a.name
        if has(a.at("affiliation",default:"")){[, #a.affiliation]}
        if has(a.at("email",default:"")){[, #a.email]}
        if a.at("corresponding",default:false){[ (corresponding author)]}
      })
    }
    sec([Abstract],"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    let ap(..ns)=[Appendix #numbering("A.1",..ns.pos())]
    set heading(numbering:ap)
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:app-eq)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  let narrative()={
    front()
    sec([Introduction],"introduction",num:true)
    s("body")
    sec([Conclusions],"conclusion",num:true)
    if named{sec([Acknowledgements],"acknowledgements");sec([Funding],"funding");sec([Conflicts of interest],"competing-interests")}
    sec([Declaration of AI use],"ai-declaration")
    sec([References],"bibliography")
    appendix()
  }
  let stringify(x)={
    if x==none{return ""}
    if x.func()==text{return x.text}
    if x.func()==parbreak or x.func()==linebreak{return "\n"}
    if x.has("children"){return x.children.map(stringify).join("")}
    if x.has("body"){return stringify(x.body)}
    ""
  }
  let image-alts(x)={
    if x.func()==image{return (x.at("alt",default:""),)}
    if x.has("children"){return x.children.map(image-alts).flatten()}
    if x.has("body"){return image-alts(x.body)}
    ()
  }
  let collect()={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        if p!=none{
          let alts=image-alts(p.body).filter(has)
          let a=alts.join("; ")
          let good=if a==stringify(p.title){""}else{a}
          let h=query(selector(heading).before(f.location())).filter(v=>v.numbering!=none).at(-1,default:none)
          let hnum=if h==none{""}else{numbering(h.numbering,..counter(heading).at(h.location()).slice(0,h.level))}
          let val=if f.numbering==none{""}else{stringify([#numbering(f.numbering,..f.counter.at(f.location()))])}
          let key=stringify([#f.supplement])+" "+val
          pdf.artifact([#metadata((chapter:hnum,number:p.number,key:key,caption:p.title,alt:good))<alt-form-row>])
        }
      }
    }
    show table:none
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show footnote:none
    show selector(list).or(enum).or(parbreak).or(line).or(rect):none
    pdf.artifact(narrative())
  }
  if form{
    set footnote.entry(separator:none)
    show footnote.entry:none
    place(top+left,collect())
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
    heading(numbering:none,[Alt-text Submission Form])
    block(width:100%,meta.title)
    context{
      let rows=query(<alt-form-row>).map(x=>x.value)
      let descriptors=if has(s("alt-long-descriptions")) { stringify(s("alt-long-descriptions")).split("\n").filter(v=>v!="") } else { () }
      let desc(r)=descriptors.filter(v=>v.starts-with(r.key+":")).map(v=>v.slice(r.key.len()+1)).join("\n")
      table(
        columns:(.095fr,.085fr,.245fr,.31fr,.265fr),stroke:.5pt,align:left+top,inset:5pt,
        table.header([Chapter no.],[Figure no.],[Caption],[Alt text (ca 150 signs including spaces)],[Long description (optional)]),
        ..rows.map(r=>(r.chapter,if r.number==none{[]}else{r.number},if r.caption==none{[]}else{r.caption},if has(r.alt){r.alt}else{[Add alternative text to this figure in the manuscript.]},desc(r))).flatten()
      )
      let unmatched=descriptors.filter(v=>not rows.any(r=>v.starts-with(r.key+":")))
      if unmatched.len()>0{heading(numbering:none,[Additional long descriptions]);unmatched.join("
")}
    }
  }else{
    narrative()
    if has(s("alt-long-descriptions")){block(width:100%,[Long descriptions are included in the Alt-text submission form.])}
  }
}
