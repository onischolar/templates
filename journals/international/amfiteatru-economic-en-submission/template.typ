
#import "/__oni__/prelude.typ": latin-serif, latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let un=au.map(own).flatten()
  let ks=un.map(u=>u.name).dedup()
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  let ft(x,p:10pt,w:"regular",i:"normal")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,style:i,x)
  let heading-lbl(b)=block(width:100%,above:6pt,below:6pt,sticky:true,ft(b,w:"bold"))
  let lead=1.55pt
  let cor=au.filter(a=>a.at("corresponding",default:false))
  let ct=cor.map(a=>{
    let e=a.at("email",default:"")
    [#nm(a)#if has(e){[, #href("mailto:"+e,e)]}]
  })
  let rt=if has(get("running_title")){get("running_title")}else{meta.title}
  let issue-topic=get("issue_topic")
  let fs(x)=text(font:latin-sans,size:10pt,top-edge:10pt,bottom-edge:0pt,x)
  set document(title:meta.title,author:au.map(nm))
  set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(width:595.25pt,height:841.85pt,margin:(x:113.4pt,top:62.35pt,bottom:212.65pt),header-ascent:0%,footer-descent:0%,
    header:context{
      let p=counter(page).get().first()
      let even=calc.rem(p,2)==0
      let x=if even{rt}else{issue-topic}
      if has(x){
        place(top+left,dy:if even{36.4pt}else{34.9pt},block(width:100%,{
          set par(justify:false,leading:lead,spacing:lead)
          align(if even{right}else{left},pad(left:if even{0pt}else{5.4pt},fs(emph(strong(x)))))
        }))
      }
    },
    footer:context{
      let p=counter(page).get().first()
      let even=calc.rem(p,2)==0
      place(top+left,dy:17.1pt,block(width:100%,fs(if even{[#p#h(1fr)#strong[Amfiteatru Economic]]}else{align(right,str(p))})))
    })
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  v(18.15pt)
  block(width:100%,sticky:true,below:6pt,align(center,par(justify: false, first-line-indent: 0pt, text(font:latin-sans,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"black",stretch:75%,upper(meta.title)))))
  if au.len()>0{
    block(width:100%,sticky:true,below:1.55pt,align(center,ft(au.map(a=>{
      let idx=own(a).map(x=>x.name).dedup().map(k=>str(ks.position(x=>x==k)+1))
      [#nm(a)#if idx.len()>0{super(idx.join(","))}
      #if a.at("corresponding",default:false){
        if a==cor.first(){footnote(numbering:_=>"*",[Corresponding author: #ct.join("; ")])}else{super("*")}
      }]
    }).join(", ",last:" and "),p:11pt,w:"bold")))
    for (i,k) in ks.enumerate(){
      let e=un.find(x=>x.name==k and has(x.at("name_en",default:"")))
      block(width:100%,above:0pt,below:1.55pt,align(center,ft([#super(str(i+1)+")") #if e==none{k}else{e.name_en}],i:"italic")))
    }
    if cor.len()>0{counter(footnote).update(0)}
    let known=au.filter(a=>has(a.at("orcid",default:"")))
    if known.len()>0{
      block(width:100%,above:9pt,below:0pt,sticky:true,ft("Authors’ ORCID",p:9pt,w:"bold"))
      for a in known{
        let o=a.orcid
        let u=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
        let s=if o.starts-with("https://orcid.org/"){o.slice(8)}else{"orcid.org/"+o}
        block(width:100%,above:0pt,below:1.35pt,ft([#nm(a): #href(u,s)],p:9pt))
      }
    }
  }
  let ab=slots.at("abstract",default:none)
  if has(ab){
    block(width:100%,above:if au.len()>0{19.75pt}else{6pt},below:0pt,sticky:true,strong("Abstract"))
    block(width:100%,below:11.55pt,ab)
  }
  let kw=get("keywords_list",d:())
  if kw.len()>0{block(width:100%,above:0pt,below:11.55pt,[#strong[Keywords:] #kw.join(", ")])}
  let jc=get("jel_classification")
  if has(jc){block(width:100%,above:0pt,below:11.55pt,[#strong[JEL Classification:] #jc])}
  set heading(numbering:none)
  show heading:k=>{
    let title=if k.body.has("text"){k.body.text}else{""}
    let unnumbered=lower(title) in ("abstract","introduction","conclusion","conclusions","references") or lower(title).match(regex("^acknowledgements?$|^acknowledgments?$"))!=none or title.match(regex("^(Appendix|Annex|Generative Artificial Intelligence)( |$)"))!=none
    let hc=counter("amf-sections")
    if unnumbered{heading-lbl(k.body)}
    else{
      hc.step(level:k.level)
      heading-lbl([
        #if title.match(regex("^[0-9]+(\\.[0-9]+)*\\.?\\s"))==none{context hc.display("1.1.");h(.35em)}
        #k.body
      ])
    }
  }
  set figure(placement:none,gap:6pt,supplement:auto)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>{
    let n=if c.numbering!=none{[#c.supplement no. #c.counter.display(c.numbering). ]}
    align(center,ft([#n#c.body],w:"bold"))
  }
  set table(inset:(x:4pt,y:2.5pt),stroke:.5pt)
  show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  {set par(spacing:lead + 6pt);slots.body}
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){heading-lbl("Acknowledgements");ack;parbreak()}
  let ai=get(if blind{"anonymous_ai_statement"}else{"ai_statement"})
  if has(ai){heading-lbl("Generative Artificial Intelligence (GenAI) usage statement");ai;parbreak()}
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
    heading-lbl("References")
    slots.at("bib_manual", default: none)
    if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:21.6pt,leading:lead,entry-spacing:lead)}
  }
  if has(slots.at("appendix",default:none)){set par(spacing:lead + 6pt);slots.appendix}
}
