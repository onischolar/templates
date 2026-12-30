#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,[],[ ],"")
  let named = not meta.is_blind
  let a = if named{meta.authors}else{()}
  let mode = meta.at("document_part",default:"main")
  let units(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=a.map(units).flatten().dedup()
  let contacts=a.filter(x=>x.at("corresponding",default:false))
  set document(title:meta.title,author:a.map(x=>x.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:31.75mm,right:31.75mm,top:25.4mm,bottom:25.4mm),numbering:none)
  set text(font:("DengXian","等线")+latin-sans,size:10.5pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:4.5pt,spacing:15pt,first-line-indent:0pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",n.pos().first())}else{n.pos().map(str).join(".")})
  show heading:set text(size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading:set block(above:15pt,below:15pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)})
  show table.cell:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  let title()={
    if has(meta.title){block(width:100%,below:15pt,sticky:true,align(center,text(size:11pt,weight:"bold",meta.title)))}
  }
  let people()=if a.len()>0{
    block(width:100%,below:15pt,align(center,a.map(x=>[
      #x.name#if units(x).len()>0{super(units(x).map(u=>numbering("a",orgs.position(z=>z==u)+1)).join(","))}#if x in contacts{super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}
    ]).join(", ")))
    for (i,u) in orgs.enumerate(){block(width:100%,below:4.5pt,[#super(numbering("a",i+1)) #u])}
    for x in contacts{
      block(width:100%,below:4.5pt,[*Corresponding author:* #x.name])
      if has(x.at("email",default:"")){block(width:100%,below:4.5pt,[Email address: #x.email])}
      if has(x.at("address",default:"")) and x.address not in units(x){block(width:100%,below:4.5pt,x.address)}
    }
    if has(s("contact-details")){s("contact-details")}
    if has(s("author-note")){s("author-note")}
    v(15pt,weak:true)
  }
  let abstract()={
    if has(s("abstract")){[*Abstract:* #s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let field(k,label,required:false)=if has(s(k)) or required{
    heading(numbering:none,outlined:false,level:1,label)
    if has(s(k)){s(k)}
  }
  let declarations()={
    field(if named{"competing-interests"}else{"competing-interests-blind"},[Declaration of Competing Interest],required:true)
    if named and (has(s("funding")) or has(s("acknowledgements"))){
      heading(numbering:none,outlined:false)[Acknowledgments]
      if has(s("funding")){s("funding");parbreak()}
      if has(s("acknowledgements")){s("acknowledgements")}
    }
    field(if named{"ethics-statement"}else{"ethics-statement-blind"},[Ethics statement])
    field(if named{"ai-declaration"}else{"ai-declaration-blind"},[Declaration of Generative AI and AI-assisted Technologies in the Writing Process])
  }
  let title-page()={
    block(width:100%,below:15pt,strong[Title Page])
    title();people();abstract();declarations()
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(supplement:[Appendix],numbering:"A.1")
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:15pt,below:15pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      }
      let tag(n)=numbering("A.1",counter(heading).get().first(),n)
      set figure(numbering:tag)
      set math.equation(numbering:n=>[(#tag(n))])
      s("appendix")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:4.5pt,entry-spacing:0pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let supplement()={
    heading(numbering:none,outlined:false)[Supplementary material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if has(s("supplementary")){s("supplementary")}
  }
  if mode=="title-page"{title-page();return}
  if mode=="supplement"{title();people();supplement();refs();return}
  if mode=="complete"{title-page();pagebreak(weak:true)}
  block(width:100%,below:15pt,strong[Manuscript])
  title()
  if mode!="complete"{people()}
  abstract()
  if has(s("body")){s("body")}
  if has(s("tables")){s("tables")}
  if has(s("figures")){s("figures")}
  appendices()
  if meta.is_blind and mode!="complete"{field("competing-interests-blind",[Declaration of Competing Interest]);field("ethics-statement-blind",[Ethics statement]);field("ai-declaration-blind",[Declaration of Generative AI and AI-assisted Technologies in the Writing Process])}
  if named and mode=="main" and ("competing-interests","funding","acknowledgements","ethics-statement","ai-declaration").any(k=>has(s(k))){block(width:100%,above:15pt,[Author declarations and acknowledgments are on the separate title page.])}
  if mode=="main" and has(s("supplementary")){block(width:100%,above:15pt,[Supplementary material is supplied separately.])}
  refs()
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);supplement()}
}
