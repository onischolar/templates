#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let part=get("document_part",d:"manuscript")
  let blind=meta.is_blind
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let nunit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  let ft(b,p:12pt,w:"regular",i:"normal")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,style:i,b)
  let lead=1.8pt
  let rt=if has(get("running_title")){get("running_title")}else{meta.title}
  let rn=if blind{""}else if has(get("running_authors")){get("running_authors")}else{names.join(", ")}
  let ranks=get("academic_titles").split("\n")
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  if part=="contributions" and au.len()>0{
    set page(paper:"a4",margin:1in,header:none,footer:none)
    block(width:100%,below:12pt,sticky:true,align(center,ft([Author Contributions],p:14pt,w:"bold")))
    par(justify: false, first-line-indent: 0pt, strong(meta.title))
    parbreak()
    let roles=get("signed_contributions").split("\n")
    for (i,a) in au.enumerate(){
      let r=roles.at(i,default:"")
      block(width:100%,above:15pt,sticky:true,[#strong(names.at(i)) #if a.at("corresponding",default:false){[(corresponding author)]}])
      if has(r){r;parbreak()}
      [Signature: #box(width:10em,stroke:(bottom:.45pt),height:12pt)]
      parbreak()
    }
  }else{
    set page(paper:"a4",margin:(x:70.9pt,top:129.25pt,bottom:85.05pt),header-ascent:0%,footer-descent:0%,
      header:context{
        let p=counter(page).get().first()
        if p>1{
          place(top+left,dy:64pt,block(width:100%,{
            let even=calc.rem(p,2)==0
            set par(leading:1.5pt,spacing:1.5pt,justify:false)
            if even{align(left,ft("Journal of International Studies",p:10pt))}
            else{grid(columns:(1fr,1fr),gutter:16pt,align(left,ft(rn,p:10pt,i:"italic")),align(right,ft(rt,p:10pt,i:"italic")))}
          }))
        }
      },
      footer:context{place(top+center,dy:23.05pt,ft(str(counter(page).get().first()),p:10pt))})
    v(-17.55pt)
    block(width:295.75pt,below:12pt,sticky:true,par(justify: false, first-line-indent: 0pt, ft(meta.title,p:16pt,w:"bold")))
    for (i,a) in au.enumerate(){
      let r=a.at("academic_title",default:ranks.at(i,default:""))
      let e=a.at("email",default:"")
      let o=a.at("orcid",default:"")
      block(width:295.75pt,above:6pt,below:6pt,breakable:true,{
        set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
        set par(justify:false,leading:1.65pt,spacing:1.65pt)
        block(width:100%,inset:(left:21.25pt),sticky:true,[
          #strong(names.at(i))#if has(r){[, #r]}#if a.at("corresponding",default:false){super("*")}
        ])
        for u in own(a).dedup(key:u=>u.name){
          block(width:100%,inset:(left:21pt),above:0pt,below:lead,emph(nunit(u)))
        }
        if has(e){block(width:100%,inset:(left:21pt),above:0pt,below:lead,emph(href("mailto:"+e,e)))}
        if has(o){
          let u=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
          block(width:100%,inset:(left:21pt),above:0pt,below:lead,emph([ORCID #href(u,o)]))
        }
        if a.at("corresponding",default:false){
          block(width:100%,inset:(left:21pt),above:0pt,ft("Corresponding Author",p:10pt,i:"italic"))
        }
      })
    }
    let abs=slots.at("abstract",default:none)
    let kw=get("keywords_list",d:())
    let jc=get("jel_classification")
    if has(abs) or kw.len()>0 or has(jc){
      block(width:373.95pt,above:6pt,below:10pt,breakable:true,{
        set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
        set par(leading:1.65pt,spacing:1.65pt,hanging-indent:21.25pt)
        if has(abs){[#strong[Abstract.] #abs];parbreak()}
        if kw.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #kw.join(", ")])}
        if has(jc){block(width:100%,above:6pt,[#strong[JEL Classification:] #jc])}
      })
    }
    set par(first-line-indent:(amount:21.25pt,all:true))
    set heading(numbering:"1.1.")
    show heading:k=>{
      let s=[#if k.numbering!=none{counter(heading).display(k.numbering);h(.4em)}#if k.level==1{upper(k.body)}else{k.body}]
      block(width:100%,above:if k.level==1{18pt}else{6pt},below:1.8pt,sticky:true,{
        set par(first-line-indent:0pt)
        pad(left:if k.level>1{21.25pt}else{0pt},ft(s,p:12pt,w:"bold"))
      })
    }
    set figure(placement:none,gap:5pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>{
      let n=if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering)]}
      if c.kind==table{
        block(sticky:c.kind == table,width:100%,{
          set par(first-line-indent:0pt)
          if has(n){align(right,n);parbreak()}
          align(center,c.body)
        })
      }else{align(center,[#n#if has(n){[. ]}#c.body])}
    }
    set table(stroke:.4pt,inset:(x:4pt,y:2pt))
    show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
    set footnote(numbering:"1")
    show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
    slots.body
    let ak=slots.at("acknowledgements",default:none)
    let fu=get("funding_statement")
    if not blind and (has(ak) or has(fu)){
      block(width:100%,above:12pt,below:3pt,sticky:true,strong("Acknowledgments"))
      if has(ak){ak;parbreak()}
      if has(fu){fu;parbreak()}
    }
    let rr=slots.at("bib_entries",default:())
    if slots.at("bibliography",default:none) not in (none,[]){
      block(width:100%,above:18pt,below:3pt,sticky:true,ft("REFERENCES",p:12pt,w:"bold"))
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:21.25pt,leading:lead,entry-spacing:lead)}
    }
    if has(slots.at("appendix",default:none)){slots.appendix}
  }
}
