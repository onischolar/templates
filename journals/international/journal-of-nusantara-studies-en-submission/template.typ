
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],())
  let part=g("document_part",d:"final")
  let anon=meta.is_blind
  let au=if anon{()}else{g("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let ft(b,p:12pt,w:"regular")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,b)
  let title()=block(width:100%,sticky:true,align(center,ft(upper(meta.title),w:"bold")))
  let lead=8.7pt
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set document(title:meta.title,author:au.map(nm))
  if au.len()>0 and part in ("cover","preview"){
    page(paper:"a4",margin:1in,header:none,footer:none,{
      set par(justify:false)
      title()
      let bios=g("author_biographies").split("\n")
      let designations=g("author_designations").split("\n")
      let tell(l,v)=if has(v){[#strong(l) #v];parbreak()}
      for (i,a) in au.enumerate(){
        block(width:100%,above:10pt,sticky:true,strong(nm(a)))
        tell("Designation:",a.at("designation",default:designations.at(i,default:"")))
        for u in own(a).dedup(key:u=>u.name){unit(u);parbreak()}
        let em=a.at("email",default:"")
        if has(em){tell("Email:",mail(em))}
        tell("Telephone:",a.at("telephone",default:if i==0{g("telephone")}else{""}))
        tell("Fax:",a.at("fax",default:if i==0{g("fax")}else{""}))
        tell("Biography:",a.at("biography",default:a.at("bio",default:bios.at(i,default:""))))
      }
    })
  }
  if part!="cover" or anon{
    set page(paper:"a4",margin:1in,header:none,footer:none)
    title()
    if part in ("final","blind") and au.len()>0{
      let all=au.map(own).flatten()
      let keys=all.map(u=>u.name).dedup()
      block(width:100%,above:12pt,below:12pt,align(center,au.map(a=>{
        let ids=own(a).map(u=>u.name).dedup().map(k=>str(keys.position(x=>x==k)+1))
        [#if a.at("corresponding",default:false){super("*")}#if ids.len()>0{super(ids.join(","))}#nm(a)]
      }).join(", ",last:" & ")))
      for (i,k) in keys.enumerate(){
        let u=all.find(x=>x.name==k and has(x.at("name_en",default:"")))
        block(width:100%,above:0pt,below:3pt,align(center,[#super(str(i+1)) #if u==none{k}else{unit(u)}]))
      }
      for a in au.filter(a=>a.at("corresponding",default:false)){
        let e=a.at("email",default:"")
        if has(e){block(width:100%,above:6pt,align(center,[#text("*")Corresponding author: #mail(e)]))}
      }
    }
    let ab=slots.at("abstract",default:none)
    let parts=(
      ("Background and Purpose",g("abstract_background_purpose")),
      ("Methodology",g("abstract_methodology")),
      ("Findings",g("abstract_findings")),
      ("Contributions",g("abstract_contributions")),
    )
    if has(ab) or parts.any(x=>has(x.last())){
      block(width:100%,above:if part in ("final","blind") and au.len()>0{23pt}else{30.5pt},below:25pt,sticky:true,align(center,ft("ABSTRACT",p:11pt,w:"bold")))
      block(width:100%,breakable:true,{
        set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
        set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
        if parts.any(x=>has(x.last())){
          for (k,vv) in parts{if has(vv){block(width:100%,below:12.65pt,[#strong(k + ":") #vv])}}
        }else{ab}
        let kw=g("keywords_list",d:())
        if kw.len()>0{block(width:100%,above:12.65pt,[#strong[Keywords:] #kw.join(", ")])}
      })
      pagebreak(weak:true)
    }
    let head(b)=block(width:100%,above:12pt,below:6pt,sticky:true,ft(upper(b),w:"bold"))
    set heading(numbering:(..a)=>{
      let z=a.pos()
      if z.len()==1{str(z.first())+".0"}else{z.map(str).join(".")}
    })
    show heading:k=>{
      let ident=if k.numbering!=none{counter(heading).display(k.numbering)}
      let contents=if k.level==1{upper(k.body)}else{k.body}
      block(width:100%,above:12pt,below:6pt,sticky:true,ft([#ident #h(.35em)#contents],w:"bold"))
    }
    set par(first-line-indent:0.5in)
    set figure(placement:none,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>align(center,if c.numbering==none{c.body}else{[#c.supplement #c.counter.display(c.numbering): #c.body]})
    set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:3pt))
    set footnote(numbering:"1")
    show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
    slots.body
    let ack=slots.at("acknowledgements",default:none)
    if part in ("final","blind") and not anon and has(ack){head("Acknowledgement");ack;parbreak()}
    let rr=slots.at("bib_entries",default:())
    if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
      head("References")
      set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:10mm,leading:1.8pt,entry-spacing:6pt)}
    }
    if has(slots.at("appendix",default:none)){slots.appendix}
  }
}
