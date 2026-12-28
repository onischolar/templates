#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let g(k)=meta.at(k,default:"")
  let part(k,title)=if k in slots {heading(numbering:none,title);slots.at(k)}
  let affs=meta.at("affiliations",default:()).map(u=>if repr(u).starts-with("\""){u}else{u.name})
  let expand(s)={
    if s==""{()}
    else if s in affs{(s,)}
    else{
      let u=affs.sorted(key:x=>0-x.len()).find(x=>s.starts-with(x+", "))
      if u==none{s.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
      else{(u,)+expand(s.slice(u.len()+2))}
    }
  }
  let affiliation(a)=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").dedup()
  let units=authors.map(affiliation).flatten().dedup()
  let numbered(u)=str(units.position(x=>x==u)+1)
  let frame(c,font:serif,s:10pt,line:3.5pt)=block(breakable:true,{
    set text(font:font,size:s);set par(first-line-indent:0pt,leading:line,spacing:line)
    c
  })
  let people(english:false)={
    let rows=authors.filter(a=>not english or a.at("name_en",default:"")!="")
    if rows.len()>0{
      align(center,frame(rows.map(a=>{
        let connected=affiliation(a).map(numbered).join(",")
        [#(if english{a.name_en}else{a.name})#if connected!=""{super(connected)}]
      }).join(if english{", "}else{"，"}),font:if english{serif}else{kai},s:12pt))
      for (i,u) in units.enumerate(){
        let t=if not english {u}else{
          rows.map(a=>{
            let k=affiliation(a).position(x=>x==u)
            if k==none{""}else{a.at("affiliation_list",default:()).filter(x=>x.at("name",default:"")!="").map(x=>x.at("name_en",default:"")).at(k,default:"")}
          }).find(s=>s!="")
        }
        if t!=none and t!="" { frame([#(i+1). #t],s:9pt) }
      }
    }
  }
  let contact(english:false)={
    if not blind{
      let a=authors.find(a=>a.at("corresponding",default:false))
      let n=if english{g("contact_name_en")}else{g("contact_name")}
      let fallback=if a==none{""}else{a.at(if english{"name_en"}else{"name"},default:"")}
      let name=if n==""{fallback}else{n}
      let mail=if g("contact_email")!=""{g("contact_email")}else if a==none{""}else{a.at("email",default:"")}
      if name!=""{
        frame([#(if english{[Corresponding author: ]}else{[通信作者：]})#name#if mail!=""{[, E-mail: #link("mailto:"+mail,mail)]}],s:9pt)
      }
    }
  }
  let judge=context{
    let p=counter(page).get().first()
    if p>1{
      let num=text(size:9pt,str(p))
      if calc.even(p){
        grid(columns:(auto,1fr),column-gutter:12pt,num,frame([#emph[Journal of Cryptologic Research]　密码学报],s:9pt))
      }else{
        let who=if blind{""}else{authors.first(default:(:)).at("name",default:"")}
        let title=g("short_title")
        grid(columns:(1fr,auto),column-gutter:10pt,frame([#if who!=""{who + (if authors.len()>1{"等："}else{"："})}#title],s:9pt),num)
      }
      line(length:100%,stroke:.5pt)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,top:28mm,bottom:26mm),header:judge,header-ascent:35%)
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>block(sticky:true,above:if it.level==1{12pt}else{8pt},below:4.5pt,{
    set text(font:sans,size:if it.level==1{12pt}else if it.level==2{11pt}else{10.5pt},weight:"bold")
    if it.numbering!=none { context [#counter(heading).display(it.numbering)#h(1em)] }
    it.body
  })
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"corollary"),figure.where(kind:"proposition"),figure.where(kind:"conjecture"),figure.where(kind:"definition"),figure.where(kind:"remark"),figure.where(kind:"example"),figure.where(kind:"proof")): it=>{
    show strong: set text(font:sans)
    it
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(.7em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show regex("[!-~]{51,}"): x=>x.text.clusters().chunks(10).map(y=>y.join("")).join(sym.zws)
  grid(columns:(1fr,1fr),align:(left,right),
    frame([密码学报　ISSN 2095-7025　CN 10-1195/TN#linebreak()#emph[Journal of Cryptologic Research]],s:8pt,line:2pt),
    frame([E-mail: #("jcr@cacrnet.org.cn")#linebreak()www.jcr.cacrnet.org.cn],s:8pt,line:2pt))
  line(length:100%,stroke:.5pt)
  let funding=not blind and ("funding" in slots or g("funding_en")!="")
  v(12pt)
  align(center,block(sticky:true,frame([#meta.title#if funding{footnote(numbering:"*",{
    if "funding" in slots{[#strong[基金项目：]#slots.funding];parbreak()}
    if g("funding_en")!=""{[#strong[Foundation: ]#g("funding_en")]}
  })}],font:sans,s:18pt,line:6pt)))
  if funding{counter(footnote).update(0)}
  v(9pt);people();contact()
  if "abstract" in slots{v(8pt);frame([#strong[摘　要：]#slots.abstract])}
  if meta.keywords_list.len()>0{frame([#strong[关键词：]#meta.keywords_list.join("；")])}
  if g("clc")!="" or g("document_code")!=""{frame([#if g("clc")!=""{[#strong[中图分类号：]#g("clc")]} #h(1.4em) #if g("document_code")!=""{[#strong[文献标识码：]#g("document_code")]}],s:9pt)}
  if g("title_en")!="" or "abstract-en" in slots{
    v(9pt)
    if g("title_en")!=""{align(center,frame(strong(g("title_en")),s:14pt,line:4.5pt))}
    people(english:true);contact(english:true)
    if "abstract-en" in slots{frame([#strong[Abstract: ]#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0{frame([#strong[Key words: ]#meta.keywords_en_list.join("; ")])}
  }
  slots.body
  if not blind{part("acknowledgements",[致谢]);part("author-contributions",[作者贡献])}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){heading(numbering:none)[参考文献];render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)}
  if "appendix" in slots {
      let ap-content=slots.at("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  if not blind{part("author-bios",[作者信息])}
}
