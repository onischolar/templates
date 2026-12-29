#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let support=get("output_part")=="supporting"
  let complete=get("output_part")=="complete"
  let has(k)=slots.at(k,default:none) not in (none,[],[ ])
  let is-cor(a)=a.at("corresponding",default:a.at("email",default:"")!="")
  let initialed(n)={
    let words=n.split(" ").filter(s=>s!="")
    if words.len()<=1{n}
    else{words.slice(0,-1).map(s=>s.split("-").map(k=>if k==""{""}else{k.clusters().first()+"."}).join("-")).join(" ")+" "+words.last()}
  }
  let byline=people.map(a=>[#a.name#if not support and is-cor(a){super([\*])}])
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.5pt,spacing:6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt,style:"italic")
  if get("output_part")=="toc-graphic"{
    let wide=get("toc_shape")=="wide"
    let w=if wide{110mm}else{55mm}
    let h=if wide{20mm}else{50mm}
    set page(width:w,height:h+8mm,margin:0pt,numbering:none)
    show figure:f=>f.body
    if has("toc-graphic"){
      set par(leading:0pt,spacing:0pt)
      set image(width:w,height:h,fit:"contain")
      grid(columns:(w,),rows:(8mm,h),gutter:0pt,inset:0pt,align:center+horizon,text(size:8pt,[For Table of Contents Only]),slots.at("toc-graphic"))
    }
    return
  }
  if support{heading[Supporting Information]}
  block(width:100%,below:10pt,text(size:16pt,weight:"bold",meta.title))
  if not support and get("short_title")!=""{block(width:100%,below:6pt,text(size:10pt,[Running title: #get("short_title")]))}
  if byline.len()>0{
    block(width:100%,below:7pt,byline.join(", "))
    if not support{
      if "dedication" in slots{block(below:6pt,emph(slots.dedication))}
      let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
      let ua=people.map(membership).flatten().dedup()
      if "author-addresses" in slots{block(width:100%,below:7pt,slots.at("author-addresses"))}
      else{
        for u in ua{
          let p=people.filter(a=>u in membership(a))
          let emails=p.filter(a=>is-cor(a)).map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
          block(width:100%,below:4pt,text(size:10pt,[#p.map(a=>initialed(a.name)).join(", ")#linebreak()#u#if emails.len()>0{[#linebreak()E-mail: #emails.map(e=>link("mailto:"+e,e)).join([; ])]}]))
        }
        let other=people.filter(a=>membership(a).len()==0 and is-cor(a)).map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
        if other.len()>0{block(width:100%,below:4pt,text(size:10pt,[E-mail: #other.map(e=>link("mailto:"+e,e)).join([; ])]))}
      }
    }
  }
  if not support{
    let keys=meta.at("keywords_list",default:())
    if keys.len()>0{block(width:100%,above:7pt,below:8pt,[*Keywords:* #keys.join(", ")])}
    if "abstract" in slots{block(width:100%,above:8pt,below:10pt,[*Abstract:* #slots.abstract])}
  }
  set figure.caption(separator:[. ])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:5pt,y:3pt))
  show table: set footnote(numbering:"a)")
  show table:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show table:set text(size:10pt)
  let eq(n)=strong[(#str(n))]
  set math.equation(numbering:eq,number-align:right)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  let section(label,key)={
    let value=slots.at(key,default:[])
    if value!=[]{heading(label);value}
  }
  if support{
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    section([Supporting information],"supporting-information")
  }else{slots.body;slots.at("tables",default:[]);slots.at("figures",default:[]);section([Additional figure legends],"figure-legends")}
  if not support{
    section([Experimental Section],"experimental-methods")
    section([Ethics Statement],if meta.is_blind{"ethics-statement-blind"}else{"ethics-statement"})
    if not meta.is_blind{section([Author Contributions],"author-contributions")}
    section([Supporting Information],"supporting-note")
    if not complete and has("supporting-information"){
      block(width:100%,above:5pt,below:5pt,text(style:"italic",[Supporting information is supplied in a separate file.]))
    }
    if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
      heading[Acknowledgements]
      if "acknowledgements" in slots{slots.acknowledgements}
      if get("funding")!=""{parbreak();get("funding")}
    }
    section([Conflict of Interest],if meta.is_blind{"conflict-of-interest-blind"}else{"conflict-of-interest"})
    section([Data Availability Statement],if meta.is_blind{"data-availability-blind"}else{"data-availability"})
  }
  if has("appendix") and not support{counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);slots.appendix}
  if has("bibliography") or has("bib_manual"){
    heading[References]
    if has("bibliography"){render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt)}else{slots.at("bib_manual")}
  }
  if not support{
    if not meta.is_blind {section([Author Biographies],"author-biographies")}
    let graphic=slots.at("toc-graphic",default:[])
    let words={if get("toc_text")!=""{text(get("toc_text"));parbreak()};slots.at("toc-text",default:[])}
    if graphic!=[] or words!=[]{
      block(width:100%,breakable:false,{
        heading[Table of Contents]
        if words!=[]{block(width:100%,below:8pt,words)}
        if complete and graphic!=[]{
          show figure:f=>f.body
          let wide=meta.at("toc_shape",default:"standard")=="wide"
          let w=if wide{110mm}else{55mm}
          let h0=if wide{20mm}else{50mm}
          set image(width:w,height:h0,fit:"contain")
          align(left,block(width:w,height:h0,align(center+horizon,graphic)))
        }
      })
    }
    if not complete and graphic!=[]{block(width:100%,above:5pt,below:5pt,text(style:"italic",[The TOC graphic is supplied in a separate file.]))}
    if complete and has("supporting-information"){
      heading[Supporting Information]
      slots.at("supporting-information")
    }
  }
}
