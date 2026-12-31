#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","cover","final")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode in ("manuscript","review-copy","final"){none}else if mode=="supplement"{"S1"}else{"1"},number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,[#strong(a.name)#if units.len()>0{linebreak();units.join("; ")}#if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}])
      if a.at("corresponding",default:false){
        block([*Correspondence:* #a.name#for v in (a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  let abstract()={
    section("Abstract","abstract")
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    keywords()
  }
  let accepted-front()={
    if present("highlights"){
      heading(numbering:none)[Highlights]
      let material=s("highlights")
      let parts=if material.has("children"){material.children}else{(material,)}
      if material.func() in (list,list.item) or parts.any(x=>x.func() in (list,list.item)){material}
      else{
        let entries=()
        let words=()
        for part in parts{
          if part.func()==parbreak{
            if words.len()>0{entries.push(words.join());words=()}
          }else{words.push(part)}
        }
        if words.len()>0{entries.push(words.join())}
        if entries.len()>0{list(..entries)}
      }
      parbreak()
    }
    section("Implications for Practice","practice-implications")
  }
  let declarations()={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    if present("conflicts"){section("Conflicts of interest","conflicts")}
    else if g("conflict_status")=="none"{heading(numbering:none)[Conflicts of interest];if people.len()==1{[The author declares no conflicts of interest.]}else{[The authors declare no conflicts of interest.]}}
    section("Data availability statement","data-availability")
    section("Author contributions","author-contributions")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
  }
  let safe-statements()={
    for (label,key) in (("Ethical considerations","anonymous-ethics"),("Consent to participate","anonymous-consent"),("Consent for publication","anonymous-consent-publication"),("Data availability","anonymous-data-availability")){section(label,key)}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=str(i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("1.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("1.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — the table follows References.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — the figure follows References; for the final file, export Separate artwork.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — the table follows References.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if (kind==table and (mode!="tables" or i>0)) or (artwork and (i>0 or mode=="manuscript")){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#upper(number-text(r.supplement)) #r.n.] #if r.title!=none{r.title}])}
      if kind==table{
        caption
        counter(footnote).update(0)
        {set footnote(numbering:"a");r.body}
      }else if artwork{
        {
          set figure(supplement:upper(number-text(r.supplement)),numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let research-body()={
    let body=s("body")
    if not present("ai-declaration"){body;return}
    let children=if body!=none and body.has("children"){body.children}else{(body,)}
    let ai-label=if meta.lang_code=="fr"{[Utilisation de l’IA]}else{[AI disclosure]}
    let i=children.position(x=>x!=none and x.func()==heading and {let title=lower(number-text(x.body));title.contains("method") or title.contains("méthod") or title.contains("research design") or title.contains("conception de la recherche")})
    if i==none{body;heading(numbering:none,if meta.lang_code=="fr"{[Méthodes – utilisation de l’IA]}else{[Methods – AI disclosure]});s("ai-declaration")}
    else{
      let h=children.at(i)
      let level=h.at("depth",default:h.at("level",default:1))
      let e=range(i+1,children.len()).find(j=>children.at(j)!=none and children.at(j).func()==heading and children.at(j).at("depth",default:children.at(j).at("level",default:1))<=level)
      let end=if e==none{children.len()}else{e}
      children.slice(0,end).join()
      block(width:100%,sticky:true,strong(ai-label))
      s("ai-declaration");parbreak()
      children.slice(end).join()
    }
  }
  let main-text()={research-body();s("figures");s("tables")}
  if mode=="title"{title();identity();if named{declarations();section("Author biography","author-biography")}}
  else if mode=="cover"{title(t:[Cover letter]);title();identity();s("cover-letter")}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section("Figure legends","figure-legends")}
  }
  else if mode=="supplement"{set page(footer:context{align(left,[#meta.title #h(1fr) S#counter(page).display()])},numbering:none);title(t:[Supporting information]);set figure(numbering:n=>"S"+str(n));set math.equation(numbering:n=>[(S#n)]);s("supplement");refs()}
  else{
    if mode=="final" and named{title();identity();declarations();pagebreak(weak:true)}
    title()
    if named and mode!="final"{identity()}
    abstract()
    if has(g("jel_codes")){block([*JEL classification:* #g("jel_codes")])}
    let accepted-content=present("highlights") or present("practice-implications")
    if mode in ("final","review-copy"){accepted-front()}
    else if accepted-content{
      notice("Highlights and implications for practice are included only after conditional acceptance. Choose Accepted final manuscript to include them.","研究亮点和实践启示仅在有条件录用后提交，请选择录用终稿导出。","研究亮點和實務啟示僅在有條件錄用後提交，請選擇錄用終稿匯出。")
    }
    let body-present=("body","figures","tables","bibliography","bib_manual","appendix","supplement","figure-legends","ai-declaration").any(present)
    if body-present{counter(page).update(0);pagebreak(weak:true)}
    set page(numbering:if body-present{"1"}else{none})
    capture(main-text(),tables:true)
    if not named{safe-statements()}
    if mode=="review-copy" and named{declarations();section("Author biography","author-biography")}
    if mode=="manuscript" and named and ("acknowledgements","author-contributions","ethics","consent-participate","consent-publication","conflicts","funding","data-availability","author-biography").any(present){
      notice("Author declarations and acknowledgments are provided on the separate title page.","声明和致谢另交。","聲明與致謝另交。")
    }
    if present("bibliography") or present("bib_manual"){pagebreak(weak:true)}
    refs()
    capture(appendix(),tables:true)
    deferred(table)
    deferred(image,artwork:mode!="final")
    section("Figure legends","figure-legends")
    if present("supplement"){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately.","补充材料另交。","補充資料另交。")}
    }
  }
}
