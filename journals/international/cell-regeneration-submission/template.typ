#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  
  
  let lead=15.6pt
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right,header-ascent:0.5in)
  set text(font:latin-serif+zh-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("submission","complete")
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure:set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(first-line-indent:0pt,justify:false);align(center,strong(meta.title))})}
  let identity()=if named{
    let correspondent=au.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if correspondent==none{correspondent=au.find(a=>has(a.at("email",default:"")))}
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if a==correspondent{text("*")}#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a==correspondent{[ (Correspondence)]}])
      if named{for (label,k) in (("Department","department"),("Location","location"),("Telephone","phone"),("Author note","note")){let v=a.at(k,default:"");if has(v){block([#label: #v])}}}
    }
    s("author-details");s("author-note")
    

    
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-main-body",[Main body]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,h) in parts{if has(s(k)){block(width:100%,[#strong(h): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  let source(note)=if has(note){note;parbreak()}
  let caption(p)=if p.number!=none{block(width:100%,sticky:p.above,[#p.number. #p.title]);p.translated}else{p.captions}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      
      p.words;caption(p);table-body(p.body);source(p.note);p.footnotes
    }
    else{p.body;caption(p);source(p.note);p.footnotes}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let single=false
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          
          {
            set heading(supplement:[Appendix],numbering:if single{none}else{(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=3{letter+"."+n.pos().slice(1).map(str).join(".")}else{none}})
            show heading.where(level:1): h=>block(width:100%,above:lead,below:lead,sticky:true,align(center,{strong([Appendix#if not single{[ #letter]}]);if h.body!=[Appendix]{linebreak();strong(h.body)}}))

            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let contents()={
    let methods()={sec("methods",[Methods]);sec(if named{"ai-methods"}else{"ai-methods-blind"},[AI use in methods])}
    sec("background",[Background])
    if g("methods_position",d:"end")=="after-background"{methods()}
    s("body")
    sec("results",[Results]);sec("discussion",[Discussion]);sec("conclusions",[Conclusions])
    if g("methods_position",d:"end")=="end"{methods()}
    s("tables");s("figures")
  }
  let na=str(g("not_applicable_declarations")).split(regex("\s*;\s*"))
  let statement(k)=if named{s(k)}else if k in ("acknowledgements","author-contributions","funding","biography"){none}else{s(k+"-blind")}
  let statement-list()={
    heading(numbering:none,outlined:false)[Declarations]
    let statements=(("ethics","Ethics approval and consent to participate"),("consent-publication","Consent for publication"),("data-availability","Data availability"),("conflicts","Competing interests"),("funding","Funding"),("author-contributions","Authors’ contributions"),("acknowledgements","Acknowledgements"))
    for (k,h) in statements{
      if named or k not in ("funding","author-contributions","acknowledgements"){
        heading(level:2,numbering:none,outlined:false,h)
        let val=statement(k)
        if k=="ethics" and has(statement("consent")){val;parbreak();statement("consent");parbreak()}
        else if has(val){val;parbreak()}
        else if k in na or h in na{[Not applicable];parbreak()}
      }
    }
    if named{sec("biography",[Authors’ information])}
    sec(if named{"ai-disclosure"}else{"ai-disclosure-blind"},[AI disclosure])
  }
  if mode=="title"{title();identity();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary information]);s("supplementary");render-appendix();sec("supplement-references",[Supplementary references]);refs();return}
  title();identity();abstract();contents()
  sec("abbreviations",[Abbreviations]);sec("notes",[Additional notes]);sec("archival-sources",[Archival sources]);statement-list()
  refs();sec("figure-legends",[Additional figure captions]);sec("table-legends",[Additional table notes])
  if mode=="complete"{sec("supplement",[Supplementary information]);s("supplementary");render-appendix();sec("supplement-references",[Supplementary references])}
  else{if has(s("supplement")) or has(s("supplementary")) or has(s("appendix")) or has(s("supplement-references")){block([Supplementary information, including appendices, is supplied separately.])}}
}
