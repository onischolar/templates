#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ],())
  let zh=meta.lang_code=="zh"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let msg(c,e)=if zh{c}else{e}
  let serif=if zh{zh-serif}else{latin-serif}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:serif,size:12pt,lang:if zh{"zh"}else{"en"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:if zh{(amount:2em,all:true)}else{0pt},leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:if zh{
    (..n)=>if n.pos().len()==1{numbering("一、",n.pos().first())}else if n.pos().len()==2{numbering("（一）",n.pos().last())}else if n.pos().len()==3{numbering("1.",n.pos().last())}else if n.pos().len()==4{numbering("（1）",n.pos().last())}else{numbering("a.",n.pos().last())}
  }else{"1.1"})
  show heading:set text(font:serif,weight:"bold",size:12pt)
  show heading:set block(width:100%,above:10pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,spacing:5pt,leading:5pt,justify:false)
  set footnote(numbering:n=>if n<=20{str.from-unicode(0x245f+n)}else if n<=35{str.from-unicode(0x323c+n)}else if n<=50{str.from-unicode(0x328d+n)}else{str(n)+"⃝"})
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,cn:zh,size:12pt,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,below:5pt,sticky:sticky,{
      set text(font:if cn{zh-serif}else{latin-serif},lang:if cn{"zh"}else{"en"},size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:a==left)
      align(a,c)
    })
  }
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k)}
  let title()={
    row(meta.title,size:18pt,bold:true,a:center,sticky:true)
    let second=if zh{f("title_en")}else{f("title_zh")}
    if has(second){row(second,cn:not zh,size:14pt,bold:true,a:center,sticky:true)}
    let additional=if zh{f("title_zh")}else{f("title_en")}
    if has(additional) and additional!=meta.title and additional!=second{row(additional,cn:zh,size:14pt,bold:true,a:center,sticky:true)}
    if has(f("journal_section")){row([#msg("投稿栏目：","Journal section: ")#f("journal_section")],size:10pt)}
  }
  let people()=if named{
    for a in authors{
      let units=a.at("affiliation_list",default:())
      let main=units.map(u=>if zh{u.name}else{u.at("name_en",default:u.name)}).filter(has).dedup()
      let translated=units.map(u=>if zh{u.at("name_en",default:"")}else{u.name}).filter(has).dedup()
      let en=a.at("name_en",default:"")
      let primary=if zh or not has(en){a.name}else{en}
      let secondary=if zh{en}else{a.name}
      row([#strong(primary)#if main.len()>0{[ · #main.join("; ")]}],a:center)
      if has(secondary) and secondary!=primary{row(secondary,cn:not zh,a:center)}
      if translated.len()>0 and translated!=main{row(translated.join("; "),cn:not zh,a:center)}
      let details=("position","degree","location","address","postal_code","email","phone","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{row(details.join("; "),size:10pt)}
    }
  }
  let summaries()={
    if has(s("abstract")){row([#strong(msg("摘要：","Abstract: "))#s("abstract")])}
    if meta.keywords_list.len()>0{row([#strong(msg("关键词：","Keywords: "))#meta.keywords_list.join(if zh{"；"}else{"; "})])}
    let seen=(s("abstract"),)
    let abstracts=if zh{(("abstract-en",false),("abstract-zh",true))}else{(("abstract-zh",true),("abstract-en",false))}
    for (k,cn) in abstracts{
      let v=s(k)
      if has(v) and v not in seen{
        row([#strong(if cn{"摘要："}else{"Abstract: "})#v],cn:cn)
        seen.push(v)
      }
    }
    let kws=f("keywords_zh")
    if zh and meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],cn:false)}
    if not zh and has(kws){row([#strong[关键词：]#kws],cn:true)}
    if not zh and meta.keywords_en_list.len()>0 and meta.keywords_en_list!=meta.keywords_list{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],cn:false)}
    if zh and has(kws) and kws!=meta.keywords_list.join("；"){row([#strong[关键词：]#kws],cn:true)}
  }
  let private-back()=if named{
    section(msg("基金项目","Funding"),"funding")
    section(msg("致谢","Acknowledgements"),"acknowledgements")
    section(msg("作者简介","Author biography"),"author-bio")
    section(msg("联系信息","Contact information"),"contact-details")
  }
  if mode=="title"{title();people();summaries();private-back();return}
  show figure.where(kind:image):set figure(supplement:msg([图],[Fig.]))
  show figure.where(kind:table):set figure(supplement:msg([表],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(inset:4pt,align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let source()={
    s("body");s("figures");s("tables")
    if has(s("appendix")){heading(numbering:none,msg([附录],[Appendix]));s("appendix")}
  }
  let only-art(input)=if has(input){
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:cap,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<jzyc-art>])
        if not source-only{
          block(width:100%,[
            #strong[#msg("图","Figure ")#n] #if cap!=none{cap}
            #if p!=none{if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note};p.footnotes}
          ])
        }
      }else if not source-only{f}
    }
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let artwork()=context{
    for (i,r) in query(<jzyc-art>).map(v=>v.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong[#msg("图","Figure ")#r.n] #if r.title!=none{r.title}])}
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  if mode=="figures"{
    capture({for k in ("body","figures","tables","appendix"){only-art(s(k))}},source-only:true)
    artwork();return
  }
  title();people();summaries()
  if mode=="complete"{source()}else{capture(source())}
  section(msg("附注","Notes"),"notes")
  section(msg("补充材料","Supplementary material"),"supplement")
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,msg([参考文献],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  private-back()
}
