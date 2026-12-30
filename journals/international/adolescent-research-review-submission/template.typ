#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:13pt,below:13pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):it=>[#strong[#it.body.]#h(.3em)]
  show ref:it=>if it.element!=none and it.element.func()==heading {link(it.target,it.element.body)}else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show figure.caption:it=>context{
    if it.kind in (image,table){
      block(width:100%,sticky:it.position==top,[#strong[#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}] #it.body])
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show footnote.entry: e=>context{
    if not query(<arr-table-note>).any(x=>x.value.loc==e.note.location()){e}
  }
  let table-with-notes(body,id,note:none)={
    counter("arr-table-note").update(0)
    context{
      {
        show footnote:f=>{
          counter("arr-table-note").step()
          context{
            let mark=numbering("a",counter("arr-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<arr-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<arr-table-note>).filter(x=>x.value.id==id){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show:oni-figures.with(layout:p=>oni-figure-layout(p))
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt);oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let decl(t,k)={
    let safe=k+"-blind"
    if named and available(k){sect(t,k)}
    else if available(safe){sect(t,safe)}
  }
  let identity(disclosures:true)=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Present address details","present-address")
    if disclosures{sect("Funding","funding");sect("Conflict of interest","conflicts")}
  }
  let af()={
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];s("appendix")}
    else{
      if cuts.first()>0{bits.slice(0,cuts.first()).join()}
      for (i,start) in cuts.enumerate(){
        let stop=cuts.at(i+1,default:bits.len())
        heading(numbering:none,[Appendix #numbering("A",i+1). #bits.at(start).body])
        bits.slice(start+1,stop).join()
      }
    }
  }
  let supplementary()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  if mode=="title"{title();identity()}
  else if mode=="acknowledgements"{title();if named{sect("Acknowledgements","acknowledgements");sect("Author contributions","author-contributions")}}
  else if mode=="biography"{title();if named{identity(disclosures:false);sect("Author affiliations and research interests","biography")}}
  else if mode=="supplement"{title();block([Adolescent Research Review]);if named{identity(disclosures:false)};supplementary();references()}
  else if mode=="cover"{title();if named{identity();sect("Cover letter","cover-letter")}}
  else{
    if named{title();identity();pagebreak(weak:true)}
    title();af()
    oni-run-in-headings(s("body"));sect("Tables","tables");sect("Figures","figures");sect("Figure captions","figure-legends")
    if named and mode=="complete"{sect("Acknowledgements","acknowledgements");sect("Author contributions","author-contributions")}
    else if named and (available("acknowledgements") or available("author-contributions")){block([Acknowledgements and author contributions are supplied separately.])}
    if (if named{"ethics"}else{"ethics-blind"}) in slots or (if named{"consent"}else{"consent-blind"}) in slots or (not named and available("conflicts-blind")){
      heading(numbering:none)[Compliance with Ethical Standards]
      if not named{decl("Conflict of interest","conflicts")}
      decl("Ethical approval","ethics");decl("Informed consent","consent")
    }
    decl("Data availability statement","data-availability");decl("Generative AI and AI-assisted technologies","ai-declaration")
    references();appendix()
    if mode=="complete"{supplementary();if named{sect("Author affiliations and research interests","biography");sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary materials are supplied separately.])}
      if named and available("biography"){block([Author affiliations and research interests are supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
